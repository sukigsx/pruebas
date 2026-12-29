#!/usr/bin/env bash

#VARIABLES PRINCIPALES
# con export son las variables necesarias para exportar al los siguientes script
#variables para el menu_info

export NombreScript="ControlScripts"
export DescripcionDelScript="Control interactivo de tus scripts"
export Correo="scripts@mbbsistemas.es"
export Web="https://repositorio.mbbsistemas.es"
export version="1.10"
conexion="Sin comprobar"
software="Sin comprobar"
actualizado="Sin comprobar"
paqueteria="No detectada"

# VARIABLE QUE RECOJEN LAS RUTAS
ruta_ejecucion=$(dirname "$(readlink -f "$0")") #es la ruta de ejecucion del script sin la / al final
ruta_escritorio=$(xdg-user-dir DESKTOP) #es la ruta de tu escritorio sin la / al final

# VARIABLES PARA LA ACTUALIZAION CON GITHUB
NombreScriptActualizar="ControlScripts.sh" #contiene el nombre del script para poder actualizar desde github
DireccionGithub="https://github.com/sukigsx/pruebas.git" #contiene la direccion de github para actualizar el script
nombre_carpeta_repositorio="pruebas" #poner el nombre de la carpeta cuando se clona el repo para poder eliminarla

# VARIABLES DE SOFTWARE NECESARIO
# Asociamos comandos con los paquetes correspondientes.
# Formato si cambian: [comando]="paquete_debian / paquete_redhat / paquete_arch"
# Formato si son iguales: [comando]="paquete_unico"
declare -A requeridos
requeridos=(
    # Requeridos para poder actualizar
        [git]="git/git/git"
        [diff]="diffutils/diffutils/diffutils"
        [sudo]="sudo/sudo/sudo"
        [ping]="iputils-ping/iputils/iputils/"
        [xdg-user-dir]="xdg-user-dirs/xdg-user-dirs/xdg-user-dirs"

    # Requeridos para el script en si
        [nano]="nano/nano/nano"
        [fzf]="fzf/fzf/fzf"
        [curl]="curl/curl/curl"
        [grep]="grep/grep/grep"
        [jq]="jq/jq/jq"
        [sed]="sed/sed/sed"
        [wget]="wget/wget/wget"
)
###########################
## FUNCIONES PRINCIPALES ##
###########################
#colores
rojo="\e[0;31m\033[1m" #rojo
verde="\e[;32m\033[1m"
azul="\e[0;34m\033[1m"
amarillo="\e[0;33m\033[1m"
rosa="\e[0;35m\033[1m"
turquesa="\e[0;36m\033[1m"
borra_colores="\033[0m\e[0m" #borra colores

#toma el control al pulsar control + c
trap ctrl_c INT
function ctrl_c()
{
clear
echo ""
echo -e "${azul} GRACIAS POR UTILIZAR MI SCRIPT${borra_colores}"
echo ""
sleep 1
exit
}

menu_info(){
# muestra el menu de sukigsx
echo ""
echo -e "${rosa}            _    _                  ${azul}   Nombre del script${borra_colores} $NombreScript"
echo -e "${rosa}  ___ _   _| | _(_) __ _ _____  __  ${azul}   Descripcion${borra_colores} $DescripcionDelScript"
echo -e "${rosa} / __| | | | |/ / |/ _\ / __\ \/ /  ${azul}   Version            =${borra_colores} $version"
echo -e "${rosa} \__ \ |_| |   <| | (_| \__ \>  <   ${azul}   Conexion Internet  =${borra_colores} $conexion"
echo -e "${rosa} |___/\__,_|_|\_\_|\__, |___/_/\_\  ${azul}   Software necesario =${borra_colores} $software"
echo -e "${rosa}                  |___/             ${azul}   Actualizado        =${borra_colores} $actualizado"
echo -e "${rosa}                                    ${azul}   Sistema paqueteria =${borra_colores} $paqueteria"
echo -e ""
echo -e "${azul} Contacto:${borra_colores} ( Correo${rosa} $Correo${borra_colores} ) ( Web${rosa} $Web${borra_colores} )${borra_colores}"
echo ""
}

#comprobar si hay actualizaciones y que lo marque en el menu_info y tambien pregunta si quieres actualizar
comprobar_actualizaciones(){

    git clone $DireccionGithub /tmp/comprobar >/dev/null 2>&1
    diff $ruta_ejecucion/$NombreScriptActualizar /tmp/comprobar/$NombreScriptActualizar >/dev/null 2>&1

    if [ $? = 0 ]
    then
        #esta actualizado, solo lo comprueba
        actualizado="SI"
        chmod -R +w /tmp/comprobar
        rm -R /tmp/comprobar
    else
        #hay que actualizar, comprueba y actualiza
        echo ""
        echo -e "${amarillo} Existe una actualizacion del script${borra_colores}"
        read -p " Quieres actualizar ? (S/n): " sino
        if [[ $sino == [sS] ]]; then
            actualizar_script
        else
            actualizado="NO"
        fi
        chmod -R +w /tmp/comprobar
        rm -R /tmp/comprobar
    fi
}

#funcion para actualizar el script
actualizar_script(){
    git clone $DireccionGithub /tmp/comprobar >/dev/null 2>&1

    cp -r /tmp/comprobar/* $ruta_ejecucion
    chmod -R +w /tmp/comprobar
    rm -R /tmp/comprobar
    echo ""
    echo -e "${amarillo} Sera necesario ejecutarlo de nuevo.${borra_colores}"

    printf " Actualizando... "
    for i in {1..20}; do
        printf "#"
        sleep 0.1
    done
    printf " [ \e[32mOK\e[0m ]\n"

    echo ""
    sleep 1
    exit
}

# Funcion para comprobar el software necesario
software_necesario(){
    # Detectamos la paqueteria y establecemos el idx_distro antes de evaluar la matriz
    paqueteria

    echo ""
    echo -e "${azul} Comprobando el software necesario.${borra_colores}"
    echo ""

    for comando in "${!requeridos[@]}"; do
        # Evaluamos si el valor de la matriz contiene variantes por barra '/'
        if [[ "${requeridos[$comando]}" == *"/"* ]]; then
            paquete_real=$(echo "${requeridos[$comando]}" | cut -d'/' -f$idx_distro)
        else
            paquete_real="${requeridos[$comando]}"
        fi

        command -v "$comando" &>/dev/null
        sino=$?
        contador=1
        while [ $sino -ne 0 ]; do
            if [ $contador -ge 4 ] || [ "$conexion" = "no" ]; then
                clear
                menu_info
                echo -e " ${amarillo}NO se puede ejecutar el script sin los paquetes necesarios ${rojo}$paquete_real${amarillo}.${borra_colores}"
                echo -e " ${amarillo}NO se ha podido instalar ${rojo}$paquete_real${amarillo}.${borra_colores}"
                echo -e " ${amarillo}Inténtelo usted con: (${borra_colores}$instalar $paquete_real${amarillo})${borra_colores}"
                echo ""
                echo -e "${azul} Listado de los paquetes necesarios para poder ejecutar el script:${borra_colores}"

                # Listar los nombres traducidos de los paquetes para comodidad del usuario
                for cmd_lista in "${!requeridos[@]}"; do
                    if [[ "${requeridos[$cmd_lista]}" == *"/"* ]]; then
                        echo -e "     $(echo "${requeridos[$cmd_lista]}" | cut -d'/' -f$idx_distro)"
                    else
                        echo -e "     ${requeridos[$cmd_lista]}"
                    fi
                done

                echo ""
                echo -e " ${rojo}No se puede ejecutar el script sin todo el software necesario.${borra_colores}"
                echo ""
                exit 1
            else
                echo -e "${amarillo} Se necesita instalar ${borra_colores}$comando${amarillo} para la ejecucion del script${borra_colores}"
                echo " Instalando $paquete_real. Intento $contador/3."

                # Ejecución de la instalación silenciosa
                $instalar "$paquete_real" &>/dev/null

                let "contador=contador+1"
                command -v "$comando" &>/dev/null
                sino=$?
            fi
        done
        echo -e " [${verde}ok${borra_colores}] $comando ($paquete_real)."
    done

    echo ""
    echo -e "${azul} Todo el software ${verde}OK${borra_colores}"
    software="SI"
}

# Función que comprueba si se ejecuta como root
check_root() {
    #clear
    #menu_info
  if [ "$EUID" -ne 0 ]; then
    #echo ""
    #echo -e "${amarillo} Se necesita privilegios de root ingresa la contraseña.${borra_colores}"

    # Pedir contraseña para sudo
    #echo -e ""

    # Validar contraseña mediante sudo -v (verifica sin ejecutar comando)
    if sudo -v; then
      echo ""
      echo -e "${verde} Autenticación correcta. Ejecutando como root...${borra_colores}"; sleep 2
      # Reejecuta el script como root
      #exec sudo "$0" "$@"
    else
      clear
      menu_info
      echo -e "${rojo} Contraseña incorrecta o acceso denegado. Saliendo del script.${borra_colores}"
      echo ""
      echo -e "${azul} Listado de los paquetes necesarios para poder ejecutar el script:${borra_colores}"
      for elemento in "${requeridos[@]}"; do
        echo -e "     $elemento"
      done
      echo ""
      echo -e "${azul} GRACIAS POR UTILIZAR MI SCRIPT${borra_colores}"
     echo ""; exit
    fi
  fi
}

# Funcion de detectar sistema de paquetado para instalar
paqueteria(){
    echo ""
    echo -e "${azul} Detectando sistema de paquetería...${borra_colores}"
    echo ""

    if command -v apt >/dev/null 2>&1; then
        echo -e "${verde} Sistema de paquetería detectado: APT (Debian, Ubuntu, Mint, etc.)${borra_colores}"
        instalar="sudo apt install -y"
        paqueteria="apt"
        idx_distro=1

    elif command -v dnf >/dev/null 2>&1; then
        echo -e "${verde} Sistema de paquetería detectado: DNF (Fedora, RHEL, Rocky, AlmaLinux)${borra_colores}"
        instalar="sudo dnf install -y"
        paqueteria="dnf"
        idx_distro=2

    elif command -v pacman >/dev/null 2>&1; then
        echo -e "${verde} Sistema de paquetería detectado: PACMAN (Arch Linux, Manjaro)${borra_colores}"
        instalar="sudo pacman -S --noconfirm"
        paqueteria="pacman"
        idx_distro=3

    else
        echo -e "${rojo} Sistema de paquetería no soportado automáticamente.${borra_colores}"
        paqueteria="No detectada"
        exit 1
    fi
}


#comprobar si se ejecuta en una terminal bash
terminal_bash() {

    shell_actual="$(ps -p $$ -o comm=)"

    if [ "$shell_actual" != "bash" ]; then
        echo -e "${amarillo} Este script ${rojo}NO${amarillo} se está ejecutando en Bash.${borra_colores}"
        echo -e "   Shell detectado: ${rojo}$shell_actual${borra_colores}"
        echo -e "   Puede ocasionar problemas ya que solo está pensado para bash."
        echo -e "   ${rojo}No${borra_colores} se procede con la instalación ni la ejecución."
        echo ""
        echo -e "${azul} GRACIAS POR UTILIZAR MI SCRIPT${borra_colores}"
        echo ""
        exit 1
    fi
}

conexion(){
#funcion de comprobar conexion a internet
#para que funciones necesita:
#   conexion ainternet
#   la paleta de colores
#   software: ping

if ping -c1 -W1 8.8.8.8 &>/dev/null
then
    conexion="SI"
    echo ""
    echo -e " Conexion a internet = ${verde}SI${borra_colores}"
else
    conexion="NO"
    echo ""
    echo -e " Conexion a internet = ${rojo}NO${borra_colores}"
fi
}

detectar_shell(){

# 1. Obtener el nombre del proceso padre real (la shell desde la que lanzas el script)
PARENT_CMD=$(ps -p "$PPID" -o comm= 2>/dev/null | tr -d '-')
SHELL_NAME=$(basename "$PARENT_CMD")

# 2. Respaldo por si ps falla: mirar variables exclusivas de cada shell
if [ -z "$SHELL_NAME" ]; then
  if [ -n "$FISH_VERSION" ]; then
    SHELL_NAME="fish"
  elif [ -n "$ZSH_VERSION" ]; then
    SHELL_NAME="zsh"
  elif [ -n "$BASH_VERSION" ]; then
    SHELL_NAME="bash"
  else
    SHELL_NAME=$(basename "$SHELL")
  fi
fi

echo -e "${azul} Shell activa detectada:${borra_colores} $SHELL_NAME"

case "$SHELL_NAME" in
  bash)
    RC_FILE="$HOME/.bashrc"
    FICHERO_CONFIGURACION="ControlScripts_bash.config"
    ;;
  zsh)
    RC_FILE="$HOME/.zshrc"
    FICHERO_CONFIGURACION="ControlScripts_zsh.config"
    ;;
  fish)
    RC_FILE="$HOME/.config/fish/config.fish"
    FICHERO_CONFIGURACION="ControlScripts_fish.config"
    #mkdir -p "$HOME/.config/fish"
    ;;
  *)
    echo -e "${rojo} Shell '${borra_colores}$SHELL_NAME${rojo}' no soportada automáticamente.${borra_colores}"
    echo -e "${amarillo} Se necesita una SHELL compatible (${borra_colores}bash zsh o fish${amarillo})${borra_colores}"
    echo ""
    exit 1
    ;;
esac
echo -e "${azul} Ruta fifero configuracion:${borra_colores} $RC_FILE"
#touch "$RC_FILE"

#if grep -qE '^[[:space:]]*fastfetch\b' "$RC_FILE"; then
#  echo "Fastfetch ya estaba configurado en $RC_FILE."
#else
#  printf "\n# Ejecutar fastfetch al abrir la terminal\nfastfetch\n" >> "$RC_FILE"
#  echo "¡Listo! Se ha añadido fastfetch a $RC_FILE."
#fi
}

#logica de inicio
clear
menu_info
conexion
if [ $conexion = "SI" ]; then
    comprobar_actualizaciones
    if [ $actualizado = "SI" ]; then
        terminal_bash
        software_necesario
        if [ "$software" = "SI" ]; then
            export software="SI"
            export conexion="SI"
            export actualizado="SI"
            #bash $ruta_ejecucion/ #PON LA RUTA
        else
            echo ""
        fi
    else
        terminal_bash
        software_necesario
        if [ $software = "SI" ]; then
            export software="SI"
            export conexion="SI"
            export actualizado="NOOOOO"
            #bash $ruta_ejecucion/ #PON LA RUTA
        else
            echo ""
        fi
    fi
else
    software_necesario
    if [ $software = "SI" ]; then
        export software="SI"
        export conexion="NO"
        export actualizado="No se ha podido comprobar la actualizacion del script"
        #bash $ruta_ejecucion/ #PON LA RUTA
    else
        echo ""
    fi
fi

sleep 2
clear
menu_info
detectar_shell
#empieza lo gordo
#comprobar si ya esta instalado.
comprobar_instalado(){
#FILE_CHECK="$HOME/.ControlScripts.config"
#BASHRC_FILE="$HOME/.bashrc"

if [ -f "$HOME/.$FICHERO_CONFIGURACION" ] && grep -q "^source /home/$(whoami)/.$FICHERO_CONFIGURACION" "$RC_FILE" 2>/dev/null; then
    while true; do
    clear
    menu_info
    echo ""
    echo -e "${azul} Menu de opciones del Ejecutar_scripts${borra_colores}"
    echo ""
    echo -e "  ${azul}1.${borra_colores} Incluir uno o varios scripts."
    echo ""
    echo -e "  ${azul}2.${borra_colores} Quitar uno o varios scripts."
    echo ""
    echo -e "  ${azul}3.${borra_colores} Guardar tus script."
    echo ""
    echo -e "  ${azul}4.${borra_colores} Instalar scripts de sukigsx"
    echo ""
    echo -e "  ${azul}5.${borra_colores} Ver los scripts que hay actualmente."
    echo ""
    echo -e " ${azul}10.${borra_colores} Desistalar."
    echo ""
    echo -e " ${azul}90.${borra_colores} Ayuda."
    echo ""
    echo -e " ${azul}99.${borra_colores} Salir."
    echo ""
    read -p " Seleccione una opción (1 - 99): " opcion

    case $opcion in
        1)  # Define las opciones del menú
            options=("" "- Scripts sencillos de un unico fichero sh" "- Aplicaciones mas complejas con varios ficheros y carpetas")

            # Utiliza fzf para mostrar el menú y obtener la selección del usuario
            selected_option=$(printf '%s\n' "${options[@]}" | fzf --prompt="Incluir scripts. (esc = atras)" --header="Selecciona un de las opciones :" --reverse --no-info)

            # Verifica la opción seleccionada y ejecuta el comando correspondiente
            case $selected_option in
                "- Scripts sencillos de un unico fichero sh")
                    #incluir uno o varios scripts
                    clear
                    echo ""
                    echo -e "${rosa} Incluir - Scripts${borra_colores}"
                    # Buscar archivos .sh en el directorio HOME, excluyendo carpetas ocultas
                    #files=$(find /home/$(whoami) -type f -name "*.sh" | grep -v '/\.')
                    files=$(find "/home/$(whoami)/" -type f -name "*.sh" -not -path '*/\.*' -not -path "/home/$(whoami)/scripts/*" -not -path "/home/$(whoami)/ejecutar_scripts/*")
                    # Usar fzf para la selección múltiple
                    selected_files=$( echo "$files" | fzf --multi --height 80% --reverse --prompt="Selecciona scripts: Info: (tab = Marcar multiple) (Enter = Seleccionar) (Esc = Salir))" --header="Scripts encontrados en tu carpeta HOME de usuario :" --no-info)
                    # Copiar los archivos seleccionados a /home/sukigsx/scripts
                    if [ -n "$selected_files" ]; then
                        echo "$selected_files" | xargs -I {} cp {} /home/$(whoami)/scripts/
                        echo ""
                        echo -e "${verde} Archivos copiados correctamente.${borra_colores}"; sleep 2
                    else
                        echo ""
                        echo -e "${amarillo} Ningun archivo seleccionado.${borra_colores}"; sleep 2
                    fi
                    ;;

                "- Aplicaciones mas complejas con varios ficheros y carpetas")
                    # Utiliza fzf para seleccionar una carpeta o directorio
                    selected_dir=$(find /home/$(whoami) -type f -name "*.sh" -exec dirname {} \; | sort -u | fzf --reverse --prompt="Incluir aplicacion en bash. (esc = atras)" --header="Seleciona la carpeta donde esta la aplicacion :" --no-info)

                    # Verifica si se ha seleccionado una carpeta
                    if [ -n "$selected_dir" ]; then
                        # Copia el contenido de la carpeta seleccionada a /home/usuario/scripts
                        cp -r "$selected_dir"/* /home/$(whoami)/scripts/
                        echo ""
                        echo -e "${verde} Contenido de la carpeta copiado exitosamente a /home/$(whoami)/scripts/${borra_colores}"; sleep 2
                    else
                        echo ""
                        echo -e "${verde}No se seleccionó ninguna carpeta.${borra_colores}"; sleep 2
                    fi
                    ;;
            *)
                    echo "Opción no válida"
                    ;;
            esac
            ;;

        2)  # Utiliza fzf para seleccionar una carpeta o directorio
            selected_dirs=$(find /home/$(whoami)/scripts -mindepth 1 -maxdepth 1 ! -name "ControlScripts.*" | fzf --reverse --prompt="Selecciona scripts y carpetas: Info: (tab = Marcar múltiples) (Enter = Seleccionar) (Esc = Salir)" --header="Selecciona lo que quieres borrar:" --no-info --multi)

            for borrar in $selected_dirs; do
                sudo rm -r $borrar
                echo ""
                echo -e "${verde}Carpeta/Fichero ${borra_colores}$borrar${verde} borrado exitosamente de /home/$(whoami)/scripts/${borra_colores}"; sleep 0.3
            done
            ;;


        3)  #guardar tus scripts
            clear
            echo ""
            echo -e "${rosa} Guardar - Scripts ${borra_colores}"
            echo ""
            read -p " Dime la ruta absoluta en donde guardar tus scripts -> " ruta_guardar
            if [ -d $ruta_guardar ]
            then
                echo ""
                # Buscar archivos .sh en el directorio HOME, excluyendo carpetas ocultas
                files=$(find "/home/$(whoami)/scripts/" -type f -name "*.sh" ! -name "ejecutar_scripts.sh")
                # Usar fzf para la selección múltiple
                selected_files=$( echo "$files" | fzf --multi --height 80% --reverse --prompt="Selecciona scripts: Info: (tab = Marcar multiple) (Enter = Seleccionar) (Esc = Salir)" --no-info)
                # Copiar los archivos seleccionados a /home/sukigsx/scripts
                if [ -n "$selected_files" ]; then
                    echo "$selected_files" | xargs -I {} cp 2>/dev/null {} $ruta_guardar
                    echo ""
                    echo -e "${verde} Archivos guardados correctamente en $ruta_guardar ${borra_colores}"; sleep 2
                else
                    echo ""
                    echo -e "${amarillo} Ningun archivo seleccionado.${borra_colores}"; sleep 2
                fi
            else
                echo ""
                mkdir $ruta_guardar
                echo -e "${amarillo} Creando carpeta de destino (${borra_colores}$ruta_guardar${amarillo})${verde} OK ${borra_colores}"
                mkdir $ruta_guardar 2>/dev/null
                echo ""
                # Buscar archivos .sh en el directorio HOME, excluyendo carpetas ocultas
                files=$(find "/home/$(whoami)/scripts/" -type f -name "*.sh" ! -name "ejecutar_scripts.sh")
                # Usar fzf para la selección múltiple
                selected_files=$( echo "$files" | fzf --multi --height 80% --reverse --prompt="Selecciona scripts: Info: (tab = Marcar multiple) (Enter = Seleccionar) (Esc = Salir)" --no-info)
                # Copiar los archivos seleccionados a /home/sukigsx/scripts
                if [ -n "$selected_files" ]; then
                    echo "$selected_files" | xargs -I {} cp 2>/dev/null {} $ruta_guardar
                    echo ""
                    echo -e "${verde} Archivos guardados correctamente en $ruta_guardar ${borra_colores}"; sleep 2
                else
                    echo ""
                    echo -e "${amarillo} Ningun archivo seleccionado.${borra_colores}"; sleep 2
                fi
            fi
            ;;

        4)
            clear
            echo ""
            echo -e "${rosa} Scripts-sukigsx ${borra_colores}"
            echo ""

            # Obtener repositorios (excluyendo algunos)
            repos=$(curl -s "https://api.github.com/users/sukigsx/repos" \
            | jq -r '.[].name' \
            | grep -vE 'sukigsx.github.io|ejecutar_scripts')

            echo -e "${azul} Lista de repositorios de sukigsx.${borra_colores}"
            echo ""

            PS3="Selecciona un repositorio: "

            select repo in $repos "Salir"; do

            # Validar selección inválida
            if [[ -z "$repo" ]]; then
                echo ""
                echo -e "${rojo} Opción inválida. Selecciona un número de la lista.${borra_colores}"
                echo ""
                continue
            fi

            case "$repo" in
            "Salir")
                echo "Saliendo..."
                break
                ;;
            *)
                echo ""
                echo -e "${verde}Seleccionaste el repositorio:${borra_colores} $repo"
                sleep 1

                DEST="/home/$(whoami)/scripts/$repo"

                # Clonar repositorio
                if ! git clone "https://github.com/sukigsx/$repo.git" "$DEST" > /dev/null 2>&1; then
                    echo -e "${rojo}Error al clonar el repositorio.${borra_colores}"
                    continue
                fi

                # Copiar contenido
                cp -r "$DEST/"* "/home/$(whoami)/scripts/"

                # Eliminar repositorio clonado
                rm -rf "$DEST" > /dev/null 2>&1

                echo -e "${verde}Archivos del repositorio${borra_colores} $repo ${verde}han sido copiados a${borra_colores} /home/$(whoami)/scripts/${borra_colores}"
                sleep 2
                break
                ;;
            esac
            done
            ;;

        5)  #ver los scripts
            clear
            menu_info
            echo ""
            echo -e "${azul} Listado de los scripts actuales en /home/$(whoami)/scripts${borra_colores}"
            echo ""
            ls -1 /home/$(whoami)/scripts/*.sh 2>/dev/null | xargs -n 1 basename
            echo -e "${azul}"
            read -p " Pulsa una tecla para continuar" pause
            echo -e ${borra_colores}
            ;;

        10)  #desistalar
            echo ""
            echo -e "${verde} Desistalando:${borra_colores}"
            echo ""
            echo -e "${amarillo} Nota.${borra_colores} Si eliminas la carpeta (scrips) y todo su contenido."
            echo -e "       Ten en cuenta que si tienes otras Shell con ControlScript"
            echo -e "       instalado tendra un funcionamiento incorrecto."
            echo ""
            while true; do
                read -rp "$(echo -e "${amarillo} Eliminar la carpeta (${borra_colores}scripts${amarillo}) de${borra_colores} $HOME${amarillo} ? ${verde}(s/n)${borra_colores}: ")" sn

                if [[ "$sn" == [sS] ]]; then
                    rm -rf "$HOME/scripts" 2>/dev/null
                    echo ""
                    echo -e " Eliminada carpeta (scripts) en $HOME/ [${verde}ok${borra_colores}]."
                    sleep 1
                    break

                elif [[ "$sn" == [nN] ]]; then
                    echo ""
                    echo -e " NO se borra la carpeta (scripts) [${verde}ok${borra_colores}]"
                    sleep 1
                    break

                else
                    echo ""
                    echo -e "${rojo} Opción no válida. Debes introducir 's' o 'n'.${borra_colores}"
                    sleep 1
                    continue
                fi
            done


            #echo -e " Eliminado carpeta (scripts) en /home/$(whoami)/ [${verde}ok${borra_colores}]."; rm -r /home/$(whoami)/scripts 2>/dev/null; sleep 1
            echo -e " Eliminado fichero de configuracion ($FICHERO_CONFIGURACION) [${verde}ok${borra_colores}]."; rm $HOME/.$FICHERO_CONFIGURACION 2>/dev/null; sleep 1
            echo -e " Eliminada la entrada en ($RC_FILE) [${verde}ok${borra_colores}]."; sed -i "\|^source $HOME/.$FICHERO_CONFIGURACION$|d" "$RC_FILE"; sleep 1
            echo ""
            echo -e "${verde} Desistalacion completa.${borra_colores}"
            echo ""
            echo -e "${amarillo} Tienes que reiniciar la terminal para que surjan efecto los cambios.${borra_colores}"
            echo ""
            read pause
            exit
            ;;

         90)  # Ayuda
            clear
            echo -e "$(cat << EOF
            ${azul}=================================================================${borra_colores}
            ${rosa}                   AYUDA - EJECUTAR_SCRIPTS                      ${borra_colores}
            ${azul}=================================================================${borra_colores}

            ${amarillo}¿Qué es Ejecutar_scripts?${borra_colores}
            Es un gestor interactivo que centraliza tus scripts en ${turquesa}$HOME/scripts/${borra_colores}
            para que puedas lanzarlos rápidamente desde cualquier terminal
            escribiendo simplemente el comando ${verde}scripts${borra_colores}.

            ${amarillo}Opciones del menú:${borra_colores}
                ${azul}1. Incluir scripts:${borra_colores}
                   Busca archivos .sh o carpetas de aplicaciones
                   en tu directorio personal y los copia a tu carpeta de scripts.

                ${azul}2. Quitar scripts:${borra_colores}
                   Permite seleccionar y eliminar scripts o
                   carpetas que ya no necesites (protege Ejecutar_scripts).
                ${azul}3. Guardar tus scripts:${borra_colores}
                   Hace una copia de seguridad de los
                   scripts que elijas en la ruta absoluta que le indiques.
                ${azul}4. Instalar scripts de sukigsx:${borra_colores}
                   Se conecta a GitHub y descarga
                   automáticamente cualquiera de mis herramientas en tu equipo.
                ${azul}5. Ver scripts actuales:${borra_colores}
                   Muestra el listado de todos los
                   scripts .sh disponibles actualmente para ejecutar.
               ${azul}10. Desinstalar:${borra_colores}
                  Elimina la configuración de tu shell ($RC_FILE)
                  y te pregunta si deseas borrar también la carpeta ${turquesa}scripts${borra_colores}.

                ${amarillo}Controles en los selectores (fzf):${borra_colores}
                            - ${verde}Flechas ↑ / ↓:${borra_colores} Moverse por la lista.
                            - ${verde}Tabulador (Tab):${borra_colores} Marcar o desmarcar varios elementos a la vez.
                            - ${verde}Enter:${borra_colores} Confirmar selección.
                            - ${verde}Esc:${borra_colores} Cancelar o volver atrás.

                ${azul}=================================================================${borra_colores}
EOF
)"
            echo ""
            read -rp "$(echo -e " ${verde}Pulsa Enter para volver al menú principal...${borra_colores}")" pause
            ;;


        99)  #Saliendo del programa.
            ctrl_c
            ;;

        *)
            echo ""
            echo -e "${amarillo} Opción no válida. Por favor, seleccione 1 o 99.${borra_colores}"
            sleep 3
            ;;
    esac
    done
else
    echo -e "${verde} Instalando:${borra_colores}"; echo ""

    #comprueba si existe la carpeta /home/usuario/.config y si no esta la crea
    if [ -d /home/$(whoami)/scripts ]
    then
        echo ""
    else
        # Crear la carpeta .config si no existe
        echo -e " Creando carpeta (scripts) en /home/$(whoami)/ [${verde}ok${borra_colores}]."; mkdir /home/$(whoami)/scripts; sleep 1
    fi

    echo -e " Creando fichero de configuracion ($FICHERO_CONFIGURACION) en /home/$(whoami)/ [${verde}ok${borra_colores}]."; cp $FICHERO_CONFIGURACION /home/$(whoami)/.$FICHERO_CONFIGURACION; sleep 1
    echo -e " Creando entrada en ($SHELL_NAME) en ($RC_FILE) [${verde}ok${borra_colores}]."; echo "source /home/$(whoami)/.$FICHERO_CONFIGURACION" >> $RC_FILE ; sleep 1
    echo -e " Incluyendo este script a tu carpeta de scripts [${verde}ok${borra_colores}]."; cp ControlScripts.sh /home/$(whoami)/scripts/; sleep 1
    echo ""
    echo -e " Instalacion completada [${verde}ok${borra_colores}] ."
    echo ""

    read -rp " Quieres eliminar la carpeta del repositorio clonada $nombre_carpeta_repositorio (S/n): " respuesta

    case "$respuesta" in
        s|S|si|SI)
            cd ..
            rm -rf "$nombre_carpeta_repositorio"
            echo ""
            echo -e "${verde} Carpeta eliminada.${borra_colores}"; sleep 1
            echo ""
            echo -e "${amarillo} Tienes que reiniciar la terminal para que surjan efecto los cambios.${borra_colores}"
            echo ""
            cd ..
            exit
            ;;
        *)
            echo ""
            echo -e " Carpeta${amarillo} NO ${borra_colores}eliminada."; sleep 1
            echo ""
            echo -e "${amarillo} Tienes que reiniciar la terminal para que surjan efecto los cambios.${borra_colores}"
            echo ""
            exit
            ;;
    esac
fi
}

clear
menu_info
comprobar_instalado

