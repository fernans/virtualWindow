# virtualWindow

`virtualWindow` is an educational Adobe AIR / ActionScript 3 prototype of an interactive "virtual window". A depth camera (Microsoft Kinect through the as3nui *AIRKinect 2* extension, or a Panasonic/Omek D-Imager through the `com.fernans.ANE.obekPlugin` extension) tracks the head of the viewer, and that position drives a parallax, multi-layer Stage3D scene (stacked desert background planes plus 2D overlays) rendered with Alternativa3D / Away3D. It can also run offline from a recorded capture or from mouse input when no camera is available.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

> **Security note:** for security and privacy reasons, some parts of the project may have been edited or removed (for example, local development paths were replaced by placeholders, and recorded camera captures and packaged builds are not included).

## Requirements / How to run

- **Language:** ActionScript 3, packaged with Adobe AIR.
- **Variants:**
  - `dev/` — Kinect variant (AIR application descriptor `virtualWindow-app.xml`, AIR 13.0). Uses `airkinect-2-core-mssdk.ane` (as3nui AIRKinect 2) and Alternativa3D 8.32 (`Alternativa3D.swc`).
  - `dev_dimager/` — D-Imager variant (AIR 4.0). Uses `com.fernans.ANE.obekPlugin`, the Panasonic/Omek D-Imager native libraries (`Dimagerdll.dll`, OpenCV 1.0 DLLs, `BodyMotion.dll`, `Gesture.dll`, `Vision.dll`, ...) and Away3D 4.1.6.
- **Toolchain:** Adobe Flash Professional CS6 (the `.fla` files are XFL archives) and/or the Adobe AIR SDK (`adt`). Native libraries are **Windows x86 (32-bit)**.
- **Hardware:** Kinect for Windows sensor (Kinect variant) or Panasonic D-Imager (D-Imager variant). Without hardware, the D-Imager variant can fall back to a recorded capture or to mouse simulation; the Kinect variant falls back to mouse input.
- **Scene:** defined at runtime by `config.xml` (stacked planes `media/desert*.png`, buttons `media/boton*.png`, optional 2D overlays). Edit `config.xml` to change images, sizes, depths and offsets.
- **Build (illustrative):** from the chosen variant folder, compile the `.fla` in Flash Professional, or package the descriptor with `adt`:
  ```
  adt -package -target native virtualWindow.exe virtualWindow-app.xml virtualWindow.swf -extdir .
  ```
  Reconfigure the SWC/ANE paths in Flash (they were replaced by `XXX-XXX-XXX (external path)`) before recompiling; the libraries are included in the repository.
- **Controls:** `Esc` quit · `S` statistics · `D` debug panel · `R` reference frame · `C` calibration cubes · `Z` camera image · drag mouse / wheel to move · `Ctrl+Backspace` reset the visit counter.

> **Large files / multimedia assets:** there is no external assets ZIP. No single file in this repository exceeds 100 MB, so all remaining media is stored in-tree. Packaged AIR applications (`*.app/`), temporary packing folders, logs, backup archives and the `test/` demo builds were intentionally excluded from this public repository.

> **Disclaimer:** this software is provided "as is", without any warranty of any kind. No liability is accepted for errors, malfunctions or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# virtualWindow (Español)

`virtualWindow` es un prototipo educativo en Adobe AIR / ActionScript 3 de una "ventana virtual" interactiva. Una cámara de profundidad (Microsoft Kinect mediante la extensión as3nui *AIRKinect 2*, o una Panasonic/Omek D-Imager mediante la extensión `com.fernans.ANE.obekPlugin`) detecta la cabeza del observador y esa posición mueve una escena Stage3D con paralaje y varias capas (planos de desierto apilados y overlays 2D) renderizada con Alternativa3D / Away3D. También puede funcionar sin cámara, a partir de una captura grabada o con el ratón.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

> **Nota de seguridad:** por motivos de seguridad y privacidad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas (por ejemplo, las rutas locales de desarrollo se sustituyeron por marcadores, y no se incluyen capturas de cámara grabadas ni builds empaquetados).

## Requisitos / Cómo ejecutar

- **Lenguaje:** ActionScript 3, empaquetado con Adobe AIR.
- **Variantes:**
  - `dev/` — variante Kinect (descriptor `virtualWindow-app.xml`, AIR 13.0). Usa `airkinect-2-core-mssdk.ane` (as3nui AIRKinect 2) y Alternativa3D 8.32 (`Alternativa3D.swc`).
  - `dev_dimager/` — variante D-Imager (AIR 4.0). Usa `com.fernans.ANE.obekPlugin`, las librerías nativas Panasonic/Omek D-Imager (`Dimagerdll.dll`, OpenCV 1.0, `BodyMotion.dll`, `Gesture.dll`, `Vision.dll`, ...) y Away3D 4.1.6.
- **Herramientas:** Adobe Flash Professional CS6 (los `.fla` son archivos XFL) y/o el Adobe AIR SDK (`adt`). Las librerías nativas son **Windows x86 (32 bits)**.
- **Hardware:** sensor Kinect for Windows (variante Kinect) o Panasonic D-Imager (variante D-Imager). Sin hardware, la variante D-Imager puede usar una captura grabada o simulación por ratón; la variante Kinect usa el ratón como respaldo.
- **Escena:** se define en tiempo de ejecución desde `config.xml` (planos apilados `media/desert*.png`, botones `media/boton*.png`, overlays 2D opcionales). Edita `config.xml` para cambiar imágenes, tamaños, profundidades y offsets.
- **Compilar (orientativo):** desde la carpeta de la variante elegida, publica el `.fla` en Flash Professional, o empaqueta el descriptor con `adt`:
  ```
  adt -package -target native virtualWindow.exe virtualWindow-app.xml virtualWindow.swf -extdir .
  ```
  Reconfigura en Flash las rutas de SWC/ANE (se sustituyeron por `XXX-XXX-XXX (external path)`) antes de recompilar; las librerías están incluidas en el repositorio.
- **Controles:** `Esc` salir · `S` estadísticas · `D` panel de depuración · `R` marco de referencia · `C` cubos de calibración · `Z` imagen de cámara · arrastrar ratón / rueda para mover · `Ctrl+Backspace` reiniciar el contador de visitas.

> **Archivos grandes / recursos multimedia:** no hay ZIP externo de assets. Ningún archivo de este repositorio supera los 100 MB, por lo que el material multimedia restante se guarda dentro del árbol. Las aplicaciones AIR empaquetadas (`*.app/`), las carpetas temporales de empaquetado, los logs, los archivos de backup y los builds de demo de `test/` se excluyeron intencionadamente de este repositorio público.

> **Aviso:** este software se ofrece "tal cual", sin ningún tipo de garantía. No se asume responsabilidad alguna por errores, fallos o daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
