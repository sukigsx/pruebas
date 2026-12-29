# ControlScripts 🚀

**ControlScripts** es un gestor interactivo en Bash diseñado para centralizar, organizar y ejecutar tus scripts de terminal rápidamente desde cualquier ubicación.

* **Autor:** sukigsx
* **Web:** [repositorio.mbbsistemas.es](https://mbbsistemas.es)
* **Contacto:** scripts@mbbsistemas.es

---

## ✨ Características principales

* **Multi-Shell:** Detecta y configura automáticamente tu entorno para **Bash**, **Zsh** o **Fish**.
* **Gestión de dependencias automática:** Detecta tu gestor de paquetes (`apt`, `dnf` o `pacman`) e instala el software necesario automáticamente.
* **Auto-actualización:** Comprueba si hay nuevas versiones en el repositorio de GitHub y actualiza el script con un solo clic.
* **Interfaz interactiva:** Utiliza `fzf` para buscar, seleccionar y gestionar múltiples archivos o carpetas de forma visual y rápida.
* **Integración con GitHub:** Permite explorar y descargar directamente otros repositorios y herramientas de `sukigsx`.

---

## 📋 Requisitos del sistema

El script verifica e instala automáticamente las siguientes herramientas si no están presentes en tu sistema:

* **Utilidades base:** `git`, `diffutils`, `sudo`, `iputils-ping`, `xdg-user-dirs`
* **Herramientas del gestor:** `fzf`, `curl`, `grep`, `jq`, `sed`, `wget`, `nano`

---

## 🛠️ Instalación

1. Clona este repositorio en tu equipo:
   ```bash
   git clone https://github.com/sukigsx/ControlScripts.git
   ```

2. Entra en la carpeta del proyecto y dale permisos de ejecución:
   ```bash
   cd pruebas
   chmod +x ControlScripts.sh
   ```

3. Ejecuta el script para iniciar la instalación automática:
   ```bash
   ./ControlScripts.sh
   ```

4. **Reinicia tu terminal** para que se cargue la configuración en tu shell (`.bashrc`, `.zshrc` o `config.fish`).

---

## 🖥️ Uso y opciones del menú

Una vez instalado, podrás gestionar tus herramientas ejecutando el script principal. El menú ofrece las siguientes opciones:

| Opción | Descripción |
| :--- | :--- |
| **1. Incluir scripts** | Busca archivos `.sh` sueltos o carpetas completas de aplicaciones en tu `$HOME` y los copia a `~/scripts/`. |
| **2. Quitar scripts** | Permite seleccionar mediante `fzf` y eliminar scripts o carpetas alojadas en `~/scripts/` (protege los archivos de `ControlScripts`). |
| **3. Guardar tus scripts** | Realiza una copia de seguridad de los scripts que selecciones hacia una ruta absoluta específica. |
| **4. Instalar scripts de sukigsx** | Consulta la API de GitHub, lista los repositorios públicos disponibles y los instala directamente en tu carpeta de scripts. |
| **5. Ver scripts actuales** | Muestra un listado limpio de todos los archivos `.sh` disponibles actualmente en `~/scripts/`. |
| **10. Desinstalar** | Elimina la configuración de tu archivo de inicio de shell y ofrece borrar la carpeta `~/scripts/`. |
| **90. Ayuda** | Muestra información detallada sobre el funcionamiento de cada apartado. |
| **99. Salir** | Cierra el programa de forma segura. |

---

## 📁 Estructura tras la instalación

* `~/scripts/`: Directorio central donde se almacenan todos tus scripts ejecutables.
* `~/.ControlScripts_<shell>.config`: Archivo de configuración oculto adaptado a tu terminal (`bash`, `zsh` o `fish`).
