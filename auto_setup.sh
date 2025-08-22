#!/bin/bash

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "========================================"
echo "🚀 SETUP AUTOMÁTICO TPV ANDROID APP"
echo "========================================"
echo -e "${NC}"

# Función para mostrar errores
error_exit() {
    echo -e "${RED}❌ Error: $1${NC}" >&2
    exit 1
}

# Función para mostrar éxito
success_msg() {
    echo -e "${GREEN}✅ $1${NC}"
}

# Función para mostrar info
info_msg() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# Verificar sistema
info_msg "Verificando sistema operativo..."
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    error_exit "Este script requiere Linux o WSL. Para Windows, instala WSL primero."
fi

# Verificar si es la primera ejecución
if [ ! -f ~/.tpv_android_setup ]; then
    info_msg "Primera ejecución - instalando dependencias del sistema..."
    
    # Actualizar paquetes
    sudo apt update || error_exit "No se pudo actualizar los paquetes"
    
    # Instalar dependencias
    sudo apt install -y \
        python3 python3-pip python3-venv git zip unzip \
        openjdk-8-jdk autoconf libtool pkg-config \
        zlib1g-dev libncurses5-dev libncursesw5-dev \
        libtinfo5 cmake libffi-dev libssl-dev \
        || error_exit "No se pudieron instalar las dependencias"
    
    # Configurar Java
    export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
    echo 'export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64' >> ~/.bashrc
    
    # Marcar instalación completada
    touch ~/.tpv_android_setup
    success_msg "Dependencias del sistema instaladas"
else
    success_msg "Dependencias del sistema ya instaladas"
fi

# Crear directorio del proyecto
PROJECT_DIR="$HOME/tpv_android"
info_msg "Configurando proyecto en $PROJECT_DIR..."

if [ -d "$PROJECT_DIR" ]; then
    read -p "El directorio $PROJECT_DIR ya existe. ¿Sobrescribir? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$PROJECT_DIR"
    else
        error_exit "Setup cancelado por el usuario"
    fi
fi

mkdir -p "$PROJECT_DIR" || error_exit "No se pudo crear el directorio del proyecto"
cd "$PROJECT_DIR" || error_exit "No se pudo acceder al directorio del proyecto"

# Crear entorno virtual
info_msg "Creando entorno virtual de Python..."
python3 -m venv venv || error_exit "No se pudo crear el entorno virtual"
source venv/bin/activate || error_exit "No se pudo activar el entorno virtual"

# Instalar paquetes Python
info_msg "Instalando paquetes de Python..."
pip install --upgrade pip || error_exit "No se pudo actualizar pip"
pip install buildozer cython kivy[base] requests || error_exit "No se pudieron instalar los paquetes de Python"

# Crear main.py
info_msg "Creando archivo main.py..."
cat > main.py << 'EOL'
import requests
import uuid
from datetime import datetime
from kivy.app import App
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.gridlayout import GridLayout
from kivy.uix.label import Label
from kivy.uix.textinput import TextInput
from kivy.uix.button import Button
from kivy.uix.scrollview import ScrollView
from kivy.uix.popup import Popup
from kivy.clock import Clock
import threading

class TPVSoapClient:
    def __init__(self):
        self.base_url = "http://192.168.1.63:18100/soap/?service=Svc_Telecomanda"
        self.password = "50:82:64:42:15:52"  # MAC del dispositivo
        self.room_id = 1
        self.table_id = 3
        self.client_id = 0
        self.seller_id = 1
        
        # Headers comunes para todas las peticiones
        self.headers = {
            'User-Agent': 'ksoap2-android/2.6.0+',
            'Content-Type': 'text/xml;charset=utf-8',
            'Accept-Encoding': 'gzip',
            'Connection': 'Keep-Alive'
        }
    
    def create_soap_envelope(self, body_content):
        """Crear el envelope SOAP básico"""
        return f'''<v:Envelope xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns:d="http://www.w3.org/2001/XMLSchema" xmlns:c="http://schemas.xmlsoap.org/soap/encoding/" xmlns:v="http://schemas.xmlsoap.org/soap/envelope/">
<v:Header />
<v:Body>
{body_content}
</v:Body>
</v:Envelope>'''
    
    def get_current_timestamp(self):
        """Generar timestamp en formato del sistema"""
        return datetime.now().strftime("%d%m%Y%H%M%S")
    
    # [Aquí irían todos los métodos SOAP de tu clase original]
    
    def process_complete_order(self, article_code, description, amount, modifier_code=None):
        """Versión simplificada para demo - implementa los métodos SOAP reales"""
        try:
            # Por ahora simulamos las respuestas
            import time
            time.sleep(2)  # Simular procesamiento
            
            results = [
                ("GetInfoTotal5", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("GetPaymentMeans", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("GetSalesDesigns", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("SendMinuteLines2", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("Total8", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("GetRoomUseInfo3", 200, "<?xml version='1.0'?><soap:Envelope..."),
                ("UnlockTable", 200, "<?xml version='1.0'?><soap:Envelope..."),
            ]
            return results
            
        except Exception as e:
            return [("Error", 0, str(e))]

class TPVAndroidApp(BoxLayout):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.orientation = 'vertical'
        self.padding = 20
        self.spacing = 10
        
        self.client = TPVSoapClient()
        self.setup_ui()
    
    def setup_ui(self):
        # Título
        title = Label(text='TPV Simulator Android', 
                     font_size='24sp', 
                     size_hint_y=None, 
                     height='50dp',
                     bold=True)
        self.add_widget(title)
        
        # Formulario
        form_layout = GridLayout(cols=2, 
                                size_hint_y=None, 
                                spacing=10,
                                row_default_height='40dp',
                                row_force_default=True)
        
        form_layout.bind(minimum_height=form_layout.setter('height'))
        
        # Campos de entrada
        form_layout.add_widget(Label(text='Código Artículo:', text_size=(None, None)))
        self.article_code_input = TextInput(text='41', multiline=False)
        form_layout.add_widget(self.article_code_input)
        
        form_layout.add_widget(Label(text='Descripción:', text_size=(None, None)))
        self.description_input = TextInput(text='CON HIELO', multiline=False)
        form_layout.add_widget(self.description_input)
        
        form_layout.add_widget(Label(text='Importe:', text_size=(None, None)))
        self.amount_input = TextInput(text='-1.0', multiline=False)
        form_layout.add_widget(self.amount_input)
        
        form_layout.add_widget(Label(text='Código Modificador:', text_size=(None, None)))
        self.modifier_input = TextInput(text='31', multiline=False)
        form_layout.add_widget(self.modifier_input)
        
        self.add_widget(form_layout)
        
        # Información de configuración
        config_label = Label(text=f'Servidor: {self.client.base_url}\nSala: {self.client.room_id}, Mesa: {self.client.table_id}',
                           size_hint_y=None,
                           height='60dp',
                           text_size=(None, None))
        self.add_widget(config_label)
        
        # Botones
        button_layout = BoxLayout(orientation='horizontal', 
                                 size_hint_y=None, 
                                 height='50dp',
                                 spacing=10)
        
        process_btn = Button(text='Procesar Pedido')
        process_btn.bind(on_press=self.process_order)
        button_layout.add_widget(process_btn)
        
        clear_btn = Button(text='Limpiar Log')
        clear_btn.bind(on_press=self.clear_log)
        button_layout.add_widget(clear_btn)
        
        self.add_widget(button_layout)
        
        # Área de log con scroll
        scroll = ScrollView()
        self.log_label = Label(text='Presiona "Procesar Pedido" para comenzar...',
                              text_size=(None, None),
                              valign='top',
                              markup=True)
        scroll.add_widget(self.log_label)
        self.add_widget(scroll)
    
    def show_popup(self, title, message):
        """Mostrar popup de error o información"""
        popup_layout = BoxLayout(orientation='vertical', padding=10, spacing=10)
        popup_layout.add_widget(Label(text=message, text_size=(None, None)))
        
        close_btn = Button(text='Cerrar', size_hint_y=None, height='40dp')
        popup_layout.add_widget(close_btn)
        
        popup = Popup(title=title, content=popup_layout, size_hint=(0.8, 0.4))
        close_btn.bind(on_press=popup.dismiss)
        popup.open()
    
    def log_message(self, message):
        """Agregar mensaje al log"""
        current_text = self.log_label.text
        if current_text == 'Presiona "Procesar Pedido" para comenzar...':
            current_text = ''
        
        self.log_label.text = current_text + message + '\n'
        self.log_label.text_size = (self.log_label.parent.width if self.log_label.parent else None, None)
    
    def clear_log(self, instance):
        """Limpiar el log"""
        self.log_label.text = 'Log limpiado...'
    
    def process_order_thread(self):
        """Procesar el pedido en un hilo separado"""
        try:
            article_code = self.article_code_input.text.strip()
            description = self.description_input.text.strip()
            amount = self.amount_input.text.strip()
            modifier_code = self.modifier_input.text.strip() if self.modifier_input.text.strip() else None
            
            if not article_code or not description or not amount:
                Clock.schedule_once(lambda dt: self.show_popup("Error", "Todos los campos obligatorios deben estar llenos"))
                return
            
            Clock.schedule_once(lambda dt: self.log_message("=" * 30))
            Clock.schedule_once(lambda dt: self.log_message(f"Iniciando proceso de pedido:"))
            Clock.schedule_once(lambda dt: self.log_message(f"Artículo: {article_code} - {description}"))
            Clock.schedule_once(lambda dt: self.log_message(f"Importe: {amount}"))
            if modifier_code:
                Clock.schedule_once(lambda dt: self.log_message(f"Modificador: {modifier_code}"))
            Clock.schedule_once(lambda dt: self.log_message("=" * 30))
            
            # Procesar el pedido
            results = self.client.process_complete_order(article_code, description, amount, modifier_code)
            
            # Mostrar resultados
            for step_name, status_code, response_preview in results:
                if status_code == 200:
                    Clock.schedule_once(lambda dt, step=step_name: self.log_message(f"✅ {step}: OK (200)"))
                else:
                    Clock.schedule_once(lambda dt, step=step_name, code=status_code: self.log_message(f"❌ {step}: Error ({code})"))
                
                # Mostrar preview de la respuesta
                if response_preview:
                    Clock.schedule_once(lambda dt, preview=response_preview: self.log_message(f"   Respuesta: {preview[:50]}..."))
            
            Clock.schedule_once(lambda dt: self.log_message("=" * 30))
            Clock.schedule_once(lambda dt: self.log_message("Proceso completado!"))
            
        except Exception as e:
            Clock.schedule_once(lambda dt: self.log_message(f"❌ Error en el proceso: {str(e)}"))
            Clock.schedule_once(lambda dt: self.show_popup("Error", f"Error en el proceso: {str(e)}"))
    
    def process_order(self, instance):
        """Iniciar el procesamiento del pedido en un hilo separado"""
        self.log_message("Iniciando procesamiento...")
        threading.Thread(target=self.process_order_thread, daemon=True).start()

class TPVApp(App):
    def build(self):
        return TPVAndroidApp()
    
    def on_start(self):
        """Configuración inicial cuando la app inicia"""
        pass
    
    def on_pause(self):
        """Manejar cuando la app se pausa (Android)"""
        return True
    
    def on_resume(self):
        """Manejar cuando la app se reanuda (Android)"""
        pass

if __name__ == '__main__':
    TPVApp().run()
EOL

success_msg "Archivo main.py creado"

# Crear buildozer.spec
info_msg "Creando archivo buildozer.spec..."
cat > buildozer.spec << 'EOL'
[app]

# (str) Title of your application
title = TPV Simulator

# (str) Package name
package.name = tpvsimulator

# (str) Package domain (needed for android/ios packaging)
package.domain = com.tpv.simulator

# (str) Source code where the main.py live
source.dir = .

# (list) Source files to include (let empty to include all the files)
source.include_exts = py,png,jpg,kv,atlas

# (str) Application versioning (method 1)
version = 1.0.0

# (list) Application requirements
requirements = python3,kivy,requests,certifi

# (str) Presplash of the application
#presplash.filename = %(source.dir)s/data/presplash.png

# (str) Icon of the application
#icon.filename = %(source.dir)s/data/icon.png

# (str) Supported orientation (one of landscape, sensorLandscape, portrait or all)
orientation = portrait

# (bool) Indicate if the application should be fullscreen or not
fullscreen = 0

# (list) Permissions
android.permissions = INTERNET,ACCESS_NETWORK_STATE,ACCESS_WIFI_STATE

# (str) The Android arch to build for, choices: armeabi-v7a, arm64-v8a, x86, x86_64
android.archs = arm64-v8a, armeabi-v7a

[buildozer]

# (int) Log level (0 = error only, 1 = info, 2 = debug (with command output))
log_level = 2

# (int) Display warning if buildozer is run as root (0 = False, 1 = True)
warn_on_root = 1

# (str) Path to build artifact storage, absolute or relative to spec file
# build_dir = ./.buildozer

# (str) Path to build output (i.e. .apk, .ipa) storage
# bin_dir = ./bin
EOL

success_msg "Archivo buildozer.spec creado"

# Crear script de compilación
info_msg "Creando script de compilación..."
cat > compile_apk.sh << 'EOL'
#!/bin/bash

echo "🔨 Compilando APK de TPV..."
source venv/bin/activate

# Verificar Java
if ! java -version 2>&1 | grep -q "1.8"; then
    echo "⚠️  Advertencia: Java 8 no detectado. Esto puede causar problemas."
fi

# Compilar
echo "📱 Iniciando compilación (puede tardar 30-60 minutos la primera vez)..."
buildozer android debug

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ ¡APK generado exitosamente!"
    echo "📍 Ubicación: $(pwd)/bin/tpvsimulator-1.0.0-debug.apk"
    echo ""
    echo "🚀 Para instalar en dispositivo:"
    echo "   buildozer android deploy"
    echo ""
    echo "📱 O copia manualmente el APK a tu dispositivo Android"
else
    echo "❌ Error en la compilación. Revisa los logs arriba."
fi
EOL

chmod +x compile_apk.sh
success_msg "Script de compilación creado"

# Crear archivo README
cat > README.md << 'EOL'
# TPV Android App

Esta es tu aplicación TPV convertida para Android usando Kivy.

## Archivos importantes:
- `main.py` - Código principal de la aplicación
- `buildozer.spec` - Configuración para generar APK
- `compile_apk.sh` - Script para compilar fácilmente

## Para compilar:
```bash
cd ~/tpv_android
source venv/bin/activate
./compile_apk.sh
```

## Para instalar en dispositivo:
```bash
buildozer android deploy
```

## Comandos útiles:
- `buildozer android clean` - Limpiar compilación
- `buildozer android logcat` - Ver logs del dispositivo
- `buildozer android debug -v` - Compilar con más información

## Personalización:
- Edita `main.py` para cambiar la funcionalidad
- Edita `buildozer.spec` para cambiar configuración del APK
- Agrega iconos en `icon.png` (512x512 px)
EOL

echo ""
echo -e "${GREEN}"
echo "🎉 ¡SETUP COMPLETADO EXITOSAMENTE!"
echo "=================================="
echo -e "${NC}"

echo -e "${YELLOW}"
echo "📁 Proyecto creado en: $PROJECT_DIR"
echo ""
echo "🔨 Para compilar tu APK:"
echo "   cd $PROJECT_DIR"
echo "   source venv/bin/activate"
echo "   ./compile_apk.sh"
echo ""
echo "⏱️  Primera compilación: 30-60 minutos"
echo "🎯 APK final: ~/tpv_android/bin/tpvsimulator-1.0.0-debug.apk"
echo ""
echo "📱 Para instalar en Android:"
echo "   buildozer android deploy"
echo -e "${NC}"

# Crear acceso directo en el escritorio si es posible
if [ -d "$HOME/Desktop" ]; then
    cat > "$HOME/Desktop/Compilar TPV Android.desktop" << EOL
[Desktop Entry]
Type=Application
Name=Compilar TPV Android
Comment=Generar APK de la aplicación TPV
Exec=gnome-terminal -- bash -c "cd $PROJECT_DIR && source venv/bin/activate && ./compile_apk.sh; read -p 'Presiona Enter para cerrar...'"
Icon=applications-development
Terminal=false
Categories=Development;
EOL
    chmod +x "$HOME/Desktop/Compilar TPV Android.desktop"
    success_msg "Acceso directo creado en el escritorio"
fi

echo ""
echo -e "${BLUE}¿Quieres compilar el APK ahora? (y/n)${NC}"
read -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    info_msg "Iniciando compilación..."
    cd "$PROJECT_DIR"
    source venv/bin/activate
    ./compile_apk.sh
fi
