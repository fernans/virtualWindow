package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;
	import flash.events.KeyboardEvent;
	import flash.media.Camera;
	import flash.media.Video;
	import flash.geom.Point;
	import flash.utils.Timer;
	import flash.net.SharedObject;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.URLRequest;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.geom.Matrix;
	import flash.display.BitmapData;
	import com.fernans.ANE.obekPlugin.obekPlugin;
	import flash.display.Bitmap;
	import flash.geom.Vector3D;
	import flash.net.Socket;
	import flash.net.SharedObject;
	
	public class DImagerMouse extends MovieClip {
		
		var modoActivo:Boolean=true;
		
		// D-Imager
		var ob:obekPlugin=null;
		var camera:MovieClip;
		
		var pulsando:Boolean=false;
		var lastPosDist:Number=NaN;
		var lastX:Number=NaN
		var lastY:Number=NaN;
		
		var timerHold:Timer=new Timer(1000);
		var lastClick:Boolean=false;
		
		var so:SharedObject=null;
		
		// MCE
		// standard port: 5150
		var mce:Socket=new Socket();
		
		public function DImagerMouse() {
			// constructor code
			stop();
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
			
			cursor.visible=false;
			
			so=SharedObject.getLocal("DImagerMouse","/");
			
			mce.connect("localhost",5150);
			
			// D-Imager init
			this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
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

			// bars
			actual.maximum=100;
			actual.minimum=0;
			pulsar.value=90;
			mover.value=10;
			amplitud.value=50;
			estabilizador.value=90;
			magnet.selected=false;
			magnetDist.value=10;
			hold.selected=false;
			holdTime.value=10;
			
			if (so!=null) {
				if (!isNaN(Number(so.data.mover))) mover.value=so.data.mover;
				if (!isNaN(Number(so.data.pulsar))) pulsar.value=so.data.pulsar;
				if (!isNaN(Number(so.data.amplitud))) amplitud.value=so.data.amplitud;
				if (!isNaN(Number(so.data.estabilizador))) estabilizador.value=so.data.estabilizador;
				if (so.data.magnet!=undefined) magnet.selected=so.data.magnet;
				if (!isNaN(Number(so.data.magnetDist))) magnetDist.value=so.data.magnetDist;
				if (so.data.hold!=undefined) hold.selected=so.data.hold;
				if (!isNaN(Number(so.data.holdTime))) holdTime.value=so.data.holdTime;
			}
			if (so!=null) {
				sliders();
			}
			
			pulsar.addEventListener(Event.CHANGE, sliders);
			mover.addEventListener(Event.CHANGE, sliders);
			amplitud.addEventListener(Event.CHANGE, sliders);
			estabilizador.addEventListener(Event.CHANGE, sliders);
			magnet.addEventListener(Event.CHANGE, sliders);
			magnetDist.addEventListener(Event.CHANGE, sliders);
			hold.addEventListener(Event.CHANGE, sliders);
			holdTime.addEventListener(Event.CHANGE, sliders);

			activo.addEventListener(Event.CHANGE, swapActivo);

			camera=new MovieClip();
			//camera.visible=false;
			addChild(camera);
			this.setChildIndex(camera,0);
			
			timerHold.addEventListener(TimerEvent.TIMER,timerClick);
		}
		
		public function keyb(e:KeyboardEvent) { 
			if ((e.keyCode==Keyboard.ESCAPE)) {// && e.ctrlKey);
				stage.nativeWindow.close();
			}
		
			if (e.keyCode==Keyboard.C) {
				camera.visible=!camera.visible;
			}
			
			if (e.keyCode==Keyboard.A) swapActivo();
		}
		
		public function swapActivo(e:Event=null) {
			this.modoActivo=!this.modoActivo;
			activo.selected=this.modoActivo;
			activo.label=(this.modoActivo)?"ACTIVO":"inactivo";
		}
		
		public function sliders(e:Event=null) {
			if (so!=null) {
				so.data.mover=mover.value;
				so.data.pulsar=pulsar.value;
				so.data.amplitud=amplitud.value;
				so.data.estabilizador=estabilizador.value;
				so.data.magnet=magnet.selected;
				so.data.magnetDist=magnetDist.value;
				so.data.hold=hold.selected;
				so.data.holdTime=holdTime.value;
				so.flush();
			}
		}
		
		public function appClosing(e:Event) {
			if (ob!=null) ob.dispose();
		}
		
		public function dimager(e:Event=null) {
			if (ob!=null && ob.isAlive()) {
				ob.processNextImage();
				// gestures
				/*
				if (ob.hasMoreGestures()) {
					ob.popNextGesture();
					var gestureName:String=ob.getGestureName();
					if (gestureName=="rightSwipeLeft") media.nextPage(); //|| gestureName=="leftSwipeLeft")
					if (gestureName=="leftSwipeRight") media.prevPage(); //gestureName=="rightSwipeRight"
					ob.releaseGesture();
				}
				//*/
				
				if (camera.visible) {
					// first time
					if (camera.numChildren==0) {
						var bm:Bitmap=new Bitmap(new BitmapData(ob.getImageWidth(),ob.getImageHeight(),false,0xFF0000));
						camera.addChild(bm);
						var sx:Number=stage.stageWidth/camera.width;
						var sy:Number=stage.stageHeight/camera.height;
						var ss:Number=1;
						if (sy<sx) ss=sy; else ss=sx;
						camera.scaleX=camera.scaleY=ss;
					}
					var b:Bitmap=(camera.getChildAt(0) as Bitmap);
					if (b!=null) {
						b.bitmapData=ob.copyRawImage(false,b.bitmapData);
					}
				} // camera.visible
				
				// loop throught posible players/candidates (max)
				log.text="";
				log.appendText("MCE Conected: "+mce.connected+"\n");
				log.appendText("mover: "+mover.value+"%   pulsar: "+pulsar.value+"%\n");
				log.appendText("amplitud: x"+(100/(100-amplitud.value)).toFixed(1)+"\n");
				log.appendText("estabilizador: "+estabilizador.value+"\n");
				if (magnet.selected) log.appendText("magnet: "+(magnetDist.value)+"\n");
				if (hold.selected) log.appendText("hold click on: "+(holdTime.value/10)+" segs.\n");
				for (var p:int=0; p<2; p++) {
					if (ob.getSkeleton(p)!=-1) {
						var hombro:Object=null;
						hombro=ob.getJointPosition(p,ob.JointID_rightShoulder,true);
						var pecho:Object=null;
						pecho=ob.getJointPosition(p,ob.JointID_waist,true);
						var cabeza:Object=null;
						cabeza=ob.getJointPosition(p,ob.JointID_neck, true);
						//torso=ob.getJointPosition(p,ob.JointID_torso,true);
						var rhand:Object=null;
						rhand=ob.getJointPosition(p,ob.JointID_rightFingerTip,true);
						var brazo:Number=ob.getCalibratedArmLength(p);
						
						if (hombro!=null && pecho!=null && cabeza!=null && rhand!=null && !isNaN(brazo)) {
							var posHombro:Vector3D=new Vector3D(hombro.x,hombro.y,hombro.z);
							var posPecho:Vector3D=new Vector3D(pecho.x,pecho.y,pecho.z);
							var posCabeza:Vector3D=new Vector3D(cabeza.x,cabeza.y,cabeza.z);
							var posRhand:Vector3D=new Vector3D(rhand.x,rhand.y,rhand.z);
							var posCenter:Vector3D=posHombro.clone();
							posCenter=posCenter.add(posPecho);
							posCenter=posCenter.add(posCabeza);
							posCenter.scaleBy(0.3333);
							
							var posRelative:Vector3D=posHombro.subtract(posRhand);
							var posDistance:Vector3D=posCenter.subtract(posRhand);
							var posDist:Number=(100*posDistance.z/brazo);
							//var posDist:Number=(100*posRelative.length/brazo);
							
							if (isNaN(lastPosDist)) lastPosDist=posDist;
							posDist=(0.75*lastPosDist)+(0.25*posDist);
							lastPosDist=posDist;
							
							log.appendText("Detectado: ");
							//log.appendText("relz: "+posRelative.z+"\n");
							//log.appendText("relz%: "+(100*posRelative.z/brazo).toFixed()+"\n");
							//log.appendText("relz%: "+posDist.toFixed()+" ("+posDistance.z+")\n");
							//log.appendText("hombro: "+hombro.z+"\n");
							//log.appendText("pecho: "+pecho.z+"\n");
							//log.appendText("cabeza: "+cabeza.z+"\n");
							//log.appendText("CENTER: "+posCenter.z+"\n");
							//log.appendText("rhand: "+rhand.z+"\n");
							//log.appendText("brazo: "+brazo+"\n");
							
							cursor.visible=false;
							//log.appendText("limit: "+(brazo*0.5)+"\n");
							//if (posRelative.z<brazo && posRelative.z>(brazo*0.5)) { // adelantado del torso, la mitad de longitud del brazo
							actual.value=posDist;
							if (modoActivo && posDist<100 && posDist>mover.value) { // adelantado del torso, la mitad de longitud del brazo
								// TEST CLICK
								cursor.visible=true;
								//if (posRelative.z>(brazo*0.8)) { // pulsando
								if (posDist>pulsar.value) { // pulsando
									log.appendText("ON\n");
									cursor.gotoAndStop("on");
									// send mouse down (just once)
									if (!pulsando) {
										if (mce.connected) mce.writeUTFBytes("mouse:lbd\n");
										//if (mce.connected) mce.writeUTFBytes("mouse:lbc\n");
									}
									pulsando=true;
								} else {	// not pulsando
									cursor.gotoAndStop("off");
									log.appendText("on\n");
									// send mouse up (just once)
									if (pulsando) {
										if (mce.connected) mce.writeUTFBytes("mouse:lbu\n");
									}
									pulsando=false;
								}
								//if (!pulsando) { //cuando pulso, dejar cursor fijo
									// mouse move
									// -1..0..1 => 0..1..2 => 0..1
									//var finx:Number=((posRelative.x/(brazo*(100-amplitud.value)/100))+1)*0.5;
									var finy:Number=(1-((posRelative.y/(brazo*(100-amplitud.value)/100))+1)*0.5);
									// -1..0..1 => -1].0..1
									var finx:Number=Math.max(0,posRelative.x/(brazo*(100-amplitud.value)/100));
									//var finy:Number=1-Math.max(0,posRelative.y/(brazo*(100-amplitud.value)/100));
									finx=Math.min(finx,1);
									finy=Math.min(finy,1);
									
									// estabilizar
									var estab:Number=1/estabilizador.value;
									var estabOld:Number=1-estab;
									if (isNaN(lastX)) lastX=finx;
									finx=(estabOld*lastX)+(estab*finx);
									if (isNaN(lastY)) lastY=finy;
									finy=(estabOld*lastY)+(estab*finy);
									// detect HOLD
									var holdMargin:Number=(magnetDist.value/1000);
									var quieto:Boolean=(Math.abs(lastX-finx)<holdMargin && Math.abs(lastY-finy)<holdMargin);
									// magnet
									log.appendText("quieto: "+quieto);
									if (magnet.selected && quieto) {
											finx=lastX;
											finy=lastY;
									}
									// click on hold
									if (hold.selected) {
										if (quieto && !timerHold.running) {
											timerHold.delay=(holdTime.value*100);
											timerHold.reset();
											timerHold.start();
										}
										if (!quieto) {
											lastClick=false;
											timerHold.stop();
										}
									}
									// store to next frame
									lastX=finx;
									lastY=finy;
								
									// cursor move
									cursor.x=finx*stage.stageWidth;
									cursor.y=finy*stage.stageHeight;
									// send MCE command
									var command:String="mouse:mt,"+((finx*65535).toFixed())+","+((finy*65535).toFixed())+"\n";
									if (mce.connected) {
										mce.writeUTFBytes(command);
										mce.flush();
									};
								//} // pulsado-fijo
							} else {
								// mano no delante
								if (pulsando) {
									// send mouse up
									if (mce.connected) mce.writeUTFBytes("mouse:lbu\n");
								}
								cursor.visible=false;
								pulsando=false;
							}
						} // had torso & hand pos
						
					} // got skeleton
				} // candidates
				
			} // ob!=null & alive
		} // dimager-func
		
		
		public function timerClick(e:Event=null) {
			if (!lastClick) {
				if (mce.connected) mce.writeUTFBytes("mouse:lbc\n");
			}
			lastClick=true;
			timerHold.reset();
			timerHold.stop();
		}

	} // class
} // package
