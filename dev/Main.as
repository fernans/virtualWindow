package  {
	
	import alternativa.engine3d.core.Camera3D;
	import alternativa.engine3d.core.Object3D;
	import alternativa.engine3d.core.Resource;
	import alternativa.engine3d.core.View;
	import alternativa.engine3d.materials.FillMaterial;
	import alternativa.engine3d.primitives.Box;

	import flash.display.Sprite;
	import flash.display.Stage3D;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.ui.Mouse;
	import flash.geom.Vector3D;
	import flash.geom.Point;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import alternativa.engine3d.primitives.Plane;
	import alternativa.engine3d.materials.Material;
	import alternativa.engine3d.materials.TextureMaterial;
	import alternativa.engine3d.resources.ExternalTextureResource;
	import alternativa.engine3d.loaders.TexturesLoader;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Matrix3D;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.display.MovieClip;
	
	// kinect
	import com.as3nui.nativeExtensions.air.kinect.*;
	import com.as3nui.nativeExtensions.air.kinect.events.*;
	import com.as3nui.nativeExtensions.air.kinect.data.User;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	
	// log
	import flash.filesystem.File;
	import flash.filesystem.FileStream;
	import flash.filesystem.FileMode;
	import flash.globalization.LocaleID;
	import flash.globalization.DateTimeFormatter;
	import flash.net.SharedObject;
		
	
	public class Main extends Sprite {
		
		private var rootContainer:Object3D;
		private var camera:Camera3D;
		private var camControl:Object3D;
		private var view:View;
		private var stage3D:Stage3D;

		/*
		// D-Imager
		var ob:obekPlugin=null;
		var dimagerCamera:MovieClip;
		//*/
		
		// ----- kinect
		var camW:Number=640;
		var camH:Number=480;
		private var device:Kinect=null;
		var kinectCamera:MovieClip;
		var usuarios:Array=new Array();
		var usuariosActivos:Number=0;
		var activeUserId:Number=NaN;
		// -----
		
		// log
		public var idCount:Number=0;
		public var actives:Number=0;
		public var so:SharedObject;
		
		// observador
		private var observador:Vector3D=new Vector3D(0,0,-1000);
		private var observadorNow:Vector3D=new Vector3D(0,0,-1000);
		private var observadorScale:Vector3D=new Vector3D(1,1,1);
		private var observadorOffet:Vector3D=new Vector3D(0,0,0);
		private var observadorSmooth:Number=0;
		private var observadorNone:Vector3D=new Vector3D(0,0,-1000);
		private var observadorNoneReset:Boolean=false;
		
		// raton
		private var lastX:Number=NaN;
		private var lastY:Number=NaN;
		private var isDown:Boolean=false;
		
		// contenido 3D
		private var ref:Object3D;
		private var cubes:Object3D;
		private var custom:Object3D;
		private var textureResources:Vector.<ExternalTextureResource> = new Vector.<ExternalTextureResource>(); 
		
		public function Main() {
			addEventListener(Event.ADDED_TO_STAGE, init);
			// log
			so=SharedObject.getLocal("count","/");
			if (!isNaN(so.data.count)) idCount=so.data.count;
		}
		
		public function init(e:Event=null) {
			// constructor code
			stage.align = StageAlign.TOP_LEFT;
			stage.scaleMode = StageScaleMode.NO_SCALE;
			stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			
			/*
			// D-Imager init
			//this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
			ob = new obekPlugin();
			try {
				ob.init();
				ob.log("obekPlugin Init");
				if (!ob.isAlive()) {
					// no real -live- camera
					ob.log("obekPlugin non real -live- camera");
					// try using camrec data
					ob.init(false,"camrec");
					if (!ob.isAlive()) {
						ob.log("no camrec");
						// no camrec data frames
						ob=null; // using no-camera (just simulation by mouse-click)
					}
				} else ob.log("obekPlugin isAlive");
			} catch (e:Error) {ob=null};
			if (ob!=null) {
				ob.log("Plugin Created");
				ob.log("Live: "+ob.isAlive());
				ob.setMaxCandidates(2);ob.log("setMaxCandidates(2)");
				ob.setMaxPlayers(1);ob.log("setMaxPlayers(1)");
				// GUI Gesture Pack
				//ob.enableGesture("rightSwipeRight");ob.log("gesture rr");
				//ob.enableGesture("rightSwipeLeft");ob.log("gesture rl");
				//ob.enableGesture("rightSwipeUp");
				//ob.enableGesture("rightSwipeDown");
				//ob.enableGesture("rightSelect");
				//ob.enableGesture("leftSwipeRight");ob.log("gesture lr");
				//ob.enableGesture("leftSwipeLeft");ob.log("gesture ll");
				//ob.enableGesture("leftSwipeUp");
				//ob.enableGesture("leftSwipeDown");
				//ob.enableGesture("leftSelect");
				ob.log("End Init");
			}
			stage.addEventListener(Event.ENTER_FRAME, dimager); // analizar eventos D-Imager
			dimagerCamera=new MovieClip();
			dimagerCamera.visible=false;
			addChild(dimagerCamera);
			this.setChildIndex(dimagerCamera,0);
			//*/
			
			// ------------- kinect
			kinectCamera=new MovieClip();
			kinectCamera.visible=false;
			addChild(kinectCamera);
			this.setChildIndex(kinectCamera,0);	// a fondo
			
			this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
				// Kinect Init
				if (Kinect.isSupported()) {
					trace("Iniciando Kinect...");
					device=Kinect.getDevice();
					var settings:KinectSettings=new KinectSettings();
					settings.rgbEnabled=true;
					settings.rgbResolution=new Point(this.camW,this.camH);
					//settings.userMaskEnabled=true;
					//settings.userMaskResolution=new Point(640/(2*fer_escalar), 480/(2*fer_escalar)); // mitad que color
				
					device.addEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
					//device.addEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camMaskUpdate);
					
					settings.skeletonEnabled=true;
					
					device.addEventListener(UserEvent.USERS_ADDED, playerEnters);
					device.addEventListener(UserEvent.USERS_REMOVED, playerExits);
					device.start(settings);
					trace("Kinect iniciada");
				} else {
					trace("no kinect");
				}	
				// inicializacion kinect completada
			// -------------
			
			
			debug.visible=false;
			
			// vista
			view = new View(stage.stageWidth, stage.stageHeight, false, 0, 0, 4);
			view.hideLogo();
			addChild(view);
			
			//scena
			rootContainer = new Object3D();
			
			// camara
			camera = new Camera3D(10, 100000);
			camera.view = view; // target render (view)
			camControl=new Object3D();
			camControl.addChild(camera);
			rootContainer.addChild(camControl);
			
			camera.diagram.visible=false;
			addChild(camera.diagram); // stadistics
			
			// crear scena
			crearScena();
		}
		
		private function post_init() {
			// init hardware accel. (stage3D)
			stage3D = stage.stage3Ds[0];
			stage3D.addEventListener(Event.CONTEXT3D_CREATE, onContextCreate);
			stage3D.requestContext3D();
		
			// interaccion
			addEventListener(MouseEvent.MOUSE_DOWN, mouseDownHandler);
			addEventListener(MouseEvent.MOUSE_UP, mouseUpHandler);
			addEventListener(MouseEvent.MOUSE_MOVE, mouseMoveHandler);
			addEventListener(MouseEvent.MOUSE_WHEEL, mouseWheelHandler);
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, keydownHandler);
		}
		
		// ----------------------------------------------------------------------------------------

		private function onContextCreate(e:Event):void {	
			for each (var resource:Resource in rootContainer.getResources(true)) {
				resource.upload((e.target as Stage3D).context3D);
			}
			stage3D.context3D.configureBackBuffer(stage.stageWidth,stage.stageHeight,4,true,true);
			// Listeners
			stage.addEventListener(Event.ENTER_FRAME, enterFrameHandler);
			
			var textureLoader:TexturesLoader = new TexturesLoader(stage3D.context3D);
			textureLoader.loadResources(textureResources, true, true);
			
			// no mostrar cubos ni planos.referencia inicialmente
			cubes.parent.removeChild(cubes);
			ref.parent.removeChild(ref);
		}
		
		
		function LookAt(CurrentObject:Object3D,Target:Vector3D):void
		{  
	          var dx:Number = Target.x - CurrentObject.x;  
	          var dy:Number = Target.y - CurrentObject.y;  
	          var dz:Number = Target.z - CurrentObject.z;
	          CurrentObject.rotationX=-Math.atan2(dy,dz);
	          CurrentObject.rotationY=Math.atan2(dx,dz);
			  CurrentObject.rotationZ=Math.PI; //0;
	          //CurrentObject.rotationZ=-Math.atan2(dx,dy);
		}
		
		private function enterFrameHandler(e:Event):void {
			
			// Width and height of view (to Auto-Resize)
			camera.view.width = stage.stageWidth;
			camera.view.height = stage.stageHeight;
			if (debug.visible) {
				debug.height=stage.stageHeight;
				debug.width=stage.stageWidth;
				//debug.scaleX=debug.scaleY;
			}
			
			// suavizar
			observador.x=(observador.x*observadorSmooth*0.01)+(observadorNow.x*(100-observadorSmooth)*0.01);
			observador.y=(observador.y*observadorSmooth*0.01)+(observadorNow.y*(100-observadorSmooth)*0.01);
			observador.z=(observador.z*observadorSmooth*0.01)+(observadorNow.z*(100-observadorSmooth)*0.01);
			
			// ajustar orietacion
			camera.z=observador.z;
			LookAt(camControl,observador);		
			
			// ajustar FOV
			camera.fov=Math.atan(Math.sqrt(camera.view.width*camera.view.width*0.25+camera.view.height*camera.view.height*0.25)/observador.z)*2;
			
			// reset initial scale
			camera.scaleX=camera.scaleY=1;
			// distort by skew
			camera.scaleX=-Math.cos(camControl.rotationY);
			camera.scaleY=-Math.cos(camControl.rotationX);
			
			//update info panel
			debug.info.text="";
			debug.info.appendText("cam: "+kinectCamera.width+"x"+kinectCamera.height);
			debug.info.appendText("\nstage: "+stage.stageWidth+"x"+stage.stageHeight);
			debug.info.appendText("\nX: "+observador.x.toFixed(2)+"\n"+"Y: "+observador.y.toFixed(2)+"\n"+"Z: "+observador.z.toFixed(2) );
			debug.info.appendText("\nrX: "+(camControl.rotationX*(180/Math.PI)).toFixed(2)+"\n"+"rY: "+(camControl.rotationY*(180/Math.PI)).toFixed(2)+"\n"+"rZ: "+(camControl.rotationZ*(180/Math.PI)).toFixed(2) );
			debug.info.appendText("\nsX: "+camera.scaleX.toFixed(4)+"\nsY: "+camera.scaleY.toFixed(4));
			
			// Render
			camera.render(stage3D);
		}
		
		// ----------------------------------------------------------------------------------------
		
		private function keydownHandler(e:KeyboardEvent) {
			if ((e.keyCode==Keyboard.ESCAPE)) {// && e.ctrlKey);
				stage.nativeWindow.close();
			}
		
			if (e.keyCode==Keyboard.S) {
				camera.diagram.visible=!camera.diagram.visible;
			}
			if (e.keyCode==Keyboard.D) {
				debug.visible=!debug.visible;
			}
			if (e.keyCode==Keyboard.R) {
				if (ref.parent==null) {
					rootContainer.addChild(ref);
				} else {
					ref.parent.removeChild(ref);
				}
			}
			if (e.keyCode==Keyboard.C) {
				if (cubes.parent==null) {
					rootContainer.addChild(cubes);
				} else {
					cubes.parent.removeChild(cubes);
				}
			}
			if (e.keyCode==Keyboard.Z) {
				kinectCamera.visible=!kinectCamera.visible;
			}
			// log
			if (e.keyCode==Keyboard.BACKSPACE && e.ctrlKey) {
				// reiniciar cuenta
				so.data.count=0; idCount=0;
				so.flush();
			}
		}
		
		// ----------------------------------------------------------------------------------------


		private function crearScena() {
			
			var box:Box;
			
			// ------------- CUBES
			cubes=new Object3D();
			var cubesMaterial:FillMaterial = new FillMaterial(0x00FF00);
			for (var xx:int=-2;xx<3;xx++)
				for (var yy:int=-2;yy<3;yy++)
					for (var zz:int=-2;zz<3;zz++)
					{
						box = new Box(10,10,10, 1,1,1, false, cubesMaterial);
						box.x=xx*25;
						box.y=yy*25;
						box.z=(zz*25)+00;
						cubes.addChild(box);
					}
			/*
			var m:Matrix3D=cubes.matrix;
			var v:Vector.<Number>=m.rawData;
			trace(m.rawData.toString());
			trace(m.rawData[12]);
			v[4]=100;
			m.rawData=v;
			//m.rawData[3]=100;
			trace(m.rawData[12]);
			trace(m.rawData.toString());
			cubes.matrix=m.clone();
			trace(cubes.matrix.rawData.toString());
			//*/
			rootContainer.addChild(cubes);

			
			// ---------------- REF
			ref=new Object3D();
			var w:Number=stage.stageWidth;
			var h:Number=stage.stageHeight;
			// principal (rojo)
			box = new Box(w,h,0, 1,1,1, false, new FillMaterial(0xFF0000));
			ref.addChild(box);
			// up (naranja)
			box = new Box(w*0.1,h*0.1,0, 1,1,1, false,  new FillMaterial(0xFF7700));
			box.y=250;
			ref.addChild(box);
			// interior (naranja)
			box = new Box(w*0.9,h*0.9,0, 1,1,1, false, new FillMaterial(0xFF7700));
			box.z=-1;
			ref.addChild(box);
			// exterior (amarillo)
			box = new Box(w*1.1,h*1.1,0, 1,1,1, false, new FillMaterial(0xFFFF00));
			box.z=1;
			ref.addChild(box);
			
			rootContainer.addChild(ref);
			
			/*
			// ref (lookat) (gris)
			box = new Box(w,h,0, 1,1,1, false, new FillMaterial(0xAAAAAA, 0.5));
			box.z=1;
			camControl.addChild(box);
			//*/
			
			var loader:URLLoader=new URLLoader();
			loader.addEventListener(Event.COMPLETE, parseXML);
			loader.load(new URLRequest("config.xml"));
		}
		
		private function parseXML(e:Event) {
			// parse XML
			var doc:XML = XML((e.target as URLLoader).data);
			//trace(doc);
			
			// user (general options)
			var user:XML=doc.user[0];
			if (user.@scaleX!=undefined) this.observadorScale.x=user.@scaleX;
			if (user.@scaleY!=undefined) this.observadorScale.y=user.@scaleY;
			if (user.@scaleZ!=undefined) this.observadorScale.z=user.@scaleZ;
			if (user.@offsetX!=undefined) this.observadorOffet.x=user.@offsetX;
			if (user.@offsetY!=undefined) this.observadorOffet.y=user.@offsetY;
			if (user.@offsetZ!=undefined) this.observadorOffet.z=user.@offsetZ;
			if (user.@smooth!=undefined) this.observadorSmooth=user.@smooth;
			// no-user
			var nouser:XML=doc.nouser[0];
			if (nouser.@x!=undefined) this.observadorNone.x=nouser.@x;
			if (nouser.@y!=undefined) this.observadorNone.y=nouser.@y;
			if (nouser.@z!=undefined) this.observadorNone.z=nouser.@z;
			if (nouser.@reset!=undefined) this.observadorNoneReset=(nouser.@reset==true);
			// escena
			var scene:XML=doc.scene[0];
			var sceneTransform:Object3D=new Object3D();
			if (scene.@scaleX!=undefined) sceneTransform.scaleX=scene.@scaleX;
			if (scene.@scaleY!=undefined) sceneTransform.scaleY=scene.@scaleY;
			if (scene.@scaleZ!=undefined) sceneTransform.scaleZ=scene.@scaleZ;
			if (scene.@offsetX!=undefined) sceneTransform.x=scene.@offsetX;
			if (scene.@offsetY!=undefined) sceneTransform.y=scene.@offsetY;
			if (scene.@offsetZ!=undefined) sceneTransform.z=scene.@offsetZ;
			// items
			trace("scene");
			for each (var item:XML in scene.*) {
				trace("  "+item.localName()+" url: "+item.@url);
				switch(item.localName()) {
					case "plane":
						var tr:ExternalTextureResource=new ExternalTextureResource(item.@url);
						textureResources.push(tr);
						var tra:ExternalTextureResource=null;
						if (item.@alpha!=undefined) {
							trace("    alpha: "+item.@alpha);
							tra=new ExternalTextureResource(item.@alpha);
							textureResources.push(tra);
						}
						var planeMat:TextureMaterial = new TextureMaterial(tr,tra);//,tr,1); //,tr,1);
						planeMat.alphaThreshold = 1; //1;
						//var planeMat:Material = new FillMaterial(0x0000FF);
						var plane:Plane= new Plane(item.@w*sceneTransform.scaleX,item.@h*sceneTransform.scaleY,1,1,true,false,planeMat,null);
						plane.x=item.@x*sceneTransform.scaleX+sceneTransform.x;
						plane.y=item.@y*sceneTransform.scaleY+sceneTransform.y;
						plane.z=item.@z*sceneTransform.scaleZ+sceneTransform.z;
						rootContainer.addChild(plane);
					break;
					default:
					break;
				}
			}
			// overlays (2D)
			trace("overlay");
			var overlay:XML=doc.overlay[0];
			for each (var item2d:XML in overlay.*) {
				trace("  "+item2d.localName()+" url: "+item2d.@url);
				switch(item2d.localName()) {
					case "image":
						if (item2d.@url!=undefined) {
							var overlayitem:Overlay=new Overlay();
							this.addChild(overlayitem);
							if (item2d.@w!=undefined) overlayitem.w=item2d.@w;
							if (item2d.@h!=undefined) overlayitem.h=item2d.@h;
							overlayitem.x=(item2d.@x!=undefined)?item2d.@x:50;
							overlayitem.y=(item2d.@y!=undefined)?item2d.@y:50;
							overlayitem.contentLoaderInfo.addEventListener(Event.COMPLETE, overlay2dLoaded);
							overlayitem.load(new URLRequest(item2d.@url));
						}
					break;
					default:
					break;
				}

			}

			// launch 3D
			post_init();
		}
		
		// ------------------------------ OVERLAY 2D
		public function overlay2dLoaded(e:Event) {
			var l:Overlay=((e.target as LoaderInfo).loader as Overlay);
			if (l!=null) {
				var aspect:Number=l.content.width/l.content.height;
				if (isNaN(l.w) && isNaN(l.h)) {
					l.w=l.h=100;
				}
				if (!isNaN(l.w)) {
					l.width=stage.stageWidth*l.w*0.01;
				}
				if (!isNaN(l.h)) {
					l.height=stage.stageHeight*l.h*0.01;
				}
				if (isNaN(l.h)) {
					// keep aspect, calcular alto
					l.height=l.width/aspect;
				}
				if (isNaN(l.w)) {
					// keep aspect, calcular ancho
					l.width=l.height*aspect;
				}
				// smooth bitmaps
				var bm:Bitmap=(l.content as Bitmap);
				if (bm!=null) bm.smoothing=true;
				// posicionar
				l.x*=stage.stageWidth*0.01;
				l.y*=stage.stageHeight*0.01;
				// centrar
				l.x-=(l.width*0.5);
				l.y-=(l.height*0.5);
			}
		}
		
		// ----------------------------------------------------------------------------------------
		
		private function mouseDownHandler(e:MouseEvent=null) {
			lastX=e.localX;
			lastY=e.localY;
			isDown=true;
		}
		private function mouseUpHandler(e:MouseEvent=null) {
			isDown=false;
		}
		private function mouseMoveHandler(e:MouseEvent=null) {
			if (e.buttonDown) {
				observadorNow.x=e.localX-(stage.stageWidth*0.5);
				observadorNow.y=-(e.localY-(stage.stageHeight*0.5));
			}
		}
		private function mouseWheelHandler(e:MouseEvent=null) {
			observadorNow.z+=e.delta;
		}
		
		// ----------------------------------------------------------------------------------------
		
		// ------------------   D-Imager
		/*
		public function appClosing(e:Event) {
			if (ob!=null) ob.dispose();
		}
		
		public function dimager(e:Event=null) {
			var tengoObservador:Boolean=false;
			if (ob!=null && ob.isAlive()) {
				ob.processNextImage();
				
				// gestures
				//if (ob.hasMoreGestures()) {
				//	ob.popNextGesture();
				//	var gestureName:String=ob.getGestureName();
				//	if (gestureName=="rightSwipeLeft") media.nextPage(); //|| gestureName=="leftSwipeLeft")
				//	if (gestureName=="leftSwipeRight") media.prevPage(); //gestureName=="rightSwipeRight"
				//	ob.releaseGesture();
				//}
								
				// first time
				if (dimagerCamera.numChildren==0) {
					var bm:Bitmap=new Bitmap(new BitmapData(ob.getImageWidth(),ob.getImageHeight(),false,0xFF0000));
					dimagerCamera.addChild(bm);
					var sx:Number=stage.stageWidth/dimagerCamera.width;
					var sy:Number=stage.stageHeight/dimagerCamera.height;
					dimagerCamera.scaleX=sx;
					dimagerCamera.scaleY=sy;
					
					// keep aspect ratio scale (+center)
					// var ss:Number=1;
					// if (sy<sx) ss=sy; else ss=sx;
					// dimagerCamera.scaleX=dimagerCamera.scaleY=ss;
					// dimagerCamera.x=(stage.stageWidth-dimagerCamera.width)*0.5;
					// dimagerCamera.y=(stage.stageHeight-dimagerCamera.height)*0.5;
				}
				if (dimagerCamera.visible) {
					var b:Bitmap=(dimagerCamera.getChildAt(0) as Bitmap);
					if (b!=null) {
						b.bitmapData=ob.copyRawImage(false,b.bitmapData);
					}
				} // camera.visible
				
				// loop throught posible players/candidates (max)
				for (var p:int=0; p<2; p++) {
					if (ob.getSkeleton(p)!=-1) {
						var cabeza:Object=null;
						cabeza=ob.getJointPosition(p,ob.JointID_head, false);
						//torso=ob.getJointPosition(p,ob.JointID_torso,true);
						cabeza.x=stage.stageWidth*((cabeza.x/160)-0.5); // escalado y offset al centro
						cabeza.y=stage.stageHeight*((cabeza.y/120)-0.5); // escalado y offset al centro (y mirror vertical) 
						cabeza.z=ob.getJointPosition(p,ob.JointID_head, true).z;
						
						cabeza.x*=this.observadorScale.x;
						cabeza.y*=this.observadorScale.y;
						cabeza.z*=-this.observadorScale.z;
						cabeza.x+=this.observadorOffet.x;
						cabeza.y+=this.observadorOffet.y;
						cabeza.z+=this.observadorOffet.z;
						if (cabeza!=null) {
							this.observadorNow=new Vector3D(cabeza.x,cabeza.y,cabeza.z);
							tengoObservador=true;
						} // had head
						
					} // got skeleton
				} // candidates

			} // ob!=null & alive
			if (!tengoObservador && !this.isDown && observadorNoneReset) this.observadorNow=this.observadorNone.clone();
		} // dimager-func
		//*/
		
		// ----------------------------------------------------------------------------------------
		// --------------------------   KINECT
		public function appClosing(e:Event) {
			if (device!=null) {
				trace("finalizando kinect");
				device.stop();
				//device.removeEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camUpdate);
				device.removeEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
				//stage.removeEventListener(Event.ENTER_FRAME, camUpdate);
				device.removeEventListener(UserEvent.USERS_ADDED, playerEnters);
				device.removeEventListener(UserEvent.USERS_REMOVED, playerExits);
				device.dispose();
			}
		}
		
		public function playerEnters(event:UserEvent=null) {
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=u;
				usuariosActivos++;
				trace("enter: "+u.userID+" ["+usuariosActivos+"]");
			}
		}
		
		public function playerExits(event:UserEvent=null) {
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=null;
				//this.globos[u.userID]=null;
				usuariosActivos--;
				trace("exits: "+u.userID+" ["+usuariosActivos+"]");
			}
		}
		
		public function camRgbUpdate(e:CameraImageEvent) {
			// modo Kinect			
			
			// mostrar imagen de camara
			// first time
			if (kinectCamera.numChildren==0) {
				var bm:Bitmap=new Bitmap(new BitmapData(this.camW,this.camH,false,0xFF0000),"auto",true);
				kinectCamera.addChild(bm);
				var sx:Number=stage.stageWidth/kinectCamera.width;
				var sy:Number=stage.stageHeight/kinectCamera.height;
				kinectCamera.scaleX=sx;
				kinectCamera.scaleY=sy;
				
				// keep aspect ratio scale (+center)
				// var ss:Number=1;
				// if (sy<sx) ss=sy; else ss=sx;
				// dimagerCamera.scaleX=dimagerCamera.scaleY=ss;
				// dimagerCamera.x=(stage.stageWidth-dimagerCamera.width)*0.5;
				// dimagerCamera.y=(stage.stageHeight-dimagerCamera.height)*0.5;
			}
			if (kinectCamera.visible) {
				var b:Bitmap=(kinectCamera.getChildAt(0) as Bitmap);
				if (b!=null) {
					b.bitmapData=e.imageData.clone(); // muestro la ultima imagen recibida
				}
			} // camera.visible

				
			// recorrer lista de usuarios detectados
			var tengoObservador:Boolean=false;
			for (var p:int=0;p<this.usuarios.length;p++) {
				if ((usuarios[p] as User)!=null) {
				
					var cabeza:Object=new Object();
					
					cabeza.x=(usuarios[p] as User).head.position.rgb.x;	// coord 2-D solo
					cabeza.y=(usuarios[p] as User).head.position.rgb.y;	// coord 2-D solo
					cabeza.z=(usuarios[p] as User).head.position.world.z;
					//*/
					// cabeza=(usuarios[p] as User).head.position.world.clone();	// get 3D coords
					
					if (cabeza.x>1 && cabeza.y>1) {
						// pasar a canonicas
						cabeza.x=((cabeza.x/camW)-0.5); // escalado y offset al centro
						cabeza.y=((cabeza.y/camH)-0.5); // escalado y offset al centro (y mirror vertical) 					
					}
					
					
					// pasar a coord de escenario
					cabeza.x*=stage.stageWidth;
					cabeza.y*=stage.stageHeight;
					
					// transformar coordenadas (ajustes de config)
					cabeza.x*=this.observadorScale.x;
					cabeza.y*=this.observadorScale.y;
					cabeza.z*=-this.observadorScale.z;
					cabeza.x+=this.observadorOffet.x;
					cabeza.y+=this.observadorOffet.y;
					cabeza.z+=this.observadorOffet.z;
					
					// consultar solo el 1er usuario en la lista
					this.observadorNow=new Vector3D(cabeza.x,cabeza.y,cabeza.z);
					if (isNaN(activeUserId)) logEntrar();	// no teniamos usuario, y ahora si
					activeUserId=(usuarios[p] as User).userID;
					tengoObservador=true;
					break;
				}
			}
			if (!tengoObservador){
				if (!isNaN(activeUserId)) logSalir();	// no tengo usuario, antes si
				activeUserId=NaN;	// indicar (a futuro) que ya no tengo usuario
			}
			
			if (!tengoObservador && !this.isDown && observadorNoneReset) this.observadorNow=this.observadorNone.clone();
			
		} // frame
		
		// ----------------------------------------------------------------------------------------
		
		// log
		public function logEntrar() {
			newId();
			log(idCount+'; "ENTER"; '+usuariosActivos);
		}
		
		public function logSalir(id:Number=NaN) {
			log(idCount+'; "LEAVE"; '+usuariosActivos);
		}
		
		public function newId():Number {
			idCount++;
			// guardar cuenta
			so.data.count=idCount;
			so.flush();
			return idCount;
		}
		
		public function log (text : String, clear : Boolean = false) : void
		{
			trace("Log: "+text);
				var file : File = File.documentsDirectory.resolvePath("Ventana_stadistics.log");
				//var file : File = File.desktopDirectory.resolvePath("Stadistics.log");
				var fileMode : String = (clear ? FileMode.WRITE : FileMode.APPEND);
			
				var fileStream : FileStream = new FileStream ();
				fileStream.open (file, fileMode);
			
				var date:Date=new Date();
				var dateformat:DateTimeFormatter=new DateTimeFormatter(LocaleID.DEFAULT,"short");
				var dateString:String=dateformat.format(date);
				
				fileStream.writeMultiByte (dateString+"; "+text+"\r\n", File.systemCharset);
				//fileStream.writeMultiByte (dateString+" >> "+text + "\r\n", File.systemCharset);
				fileStream.close ();
		} 
		
		// ---------------------
	}
	
}
