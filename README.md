# NoticIAs 🗞️✨

**NoticIAs** es una aplicación nativa para iOS construida con SwiftUI que trae las noticias más relevantes de múltiples fuentes (Xataka, Applesfera, MacRumors, BBC Mundo, RT) y las resume inteligentemente de forma **totalmente local y privada** directamente en tu dispositivo utilizando **Gemma 4B E4B**, ejecutándose a través del motor LiteRT en la GPU (Metal) de tu iPhone/iPad.

¡Olvídate de suscripciones en la nube o problemas de privacidad! Toda la inferencia de Inteligencia Artificial ocurre "on-device".

---

## 🚀 Características Principales

* **Resúmenes con IA Local:** Análisis y resúmenes generados por el LLM de Google (Gemma 4B) sin necesidad de internet.
* **Diseño Nativo y Fluido:** Arquitectura moderna en SwiftUI con modos visuales (Claro, Noche y un modo especial de Lectura).
* **Multi-Fuente (RSS):** Agregador automático de feeds RSS configurados para extraer el contenido más relevante.
* **Sistema de Caché Inteligente:** Los resúmenes se guardan localmente para ahorrar batería y no re-procesar noticias ya vistas.
* **Procesamiento de Metal:** Usa la potencia de la GPU de Apple a través de LiteRT para una velocidad de inferencia increíble en un dispositivo móvil.

## 🛠️ Requisitos del Sistema

* **Hardware:** iPhone 15 Pro, iPhone 15 Pro Max, o cualquier dispositivo posterior con chip A17 Pro / M1 o superior (se recomiendan al menos 8GB de RAM unificada para el modelo de 4B).
* **Software:** iOS 17.0+ / iPadOS 17.0+
* **Herramientas:** Xcode 15+

## 📥 Instalación y Configuración del Modelo

Debido a que el modelo **Gemma 4B** es muy pesado (varios Gigabytes) y está protegido bajo la licencia abierta de Google, **no se incluye en este repositorio**.

Para ejecutar la aplicación:
1. Clona este repositorio: `git clone https://github.com/tu-usuario/NoticIAs.git`
2. Ve a [Kaggle Models](https://www.kaggle.com/models/google/gemma) o [Hugging Face](https://huggingface.co/google/gemma-2b-it) y descarga los pesos del modelo Gemma optimizados para LiteRT (formato `.bin` o `.tflite`).
3. Añade los archivos del modelo a tu proyecto en Xcode o en el directorio temporal configurado en la app (`GemmaService`).
4. Compila y ejecuta en un **dispositivo real** (los simuladores no aprovechan Metal para la inferencia de LLMs y fallarán por falta de memoria).

## ⚖️ Licencias y Notas Legales

* **Código de la App:** Este código se comparte con propósitos educativos. (Puedes elegir aquí tu licencia, por ejemplo, MIT).
* **Fuentes de Noticias (RSS):** Todo el contenido de las noticias, marcas registradas y artículos originales pertenecen a sus respectivos autores y medios (Xataka, Apple, BBC, RT, etc.). Esta app simplemente actúa como un lector RSS estándar y no clona ni almacena comercialmente su contenido.
* **Modelo Gemma:** El uso del modelo Gemma de Google está sujeto a los [Términos de Uso de Gemma](https://ai.google.dev/gemma/terms). Esta aplicación no distribuye el modelo.

## 👨‍💻 Autor

Desarrollado por [Tu Nombre / Usuario] usando las capacidades locales más avanzadas de los procesadores de Apple.
