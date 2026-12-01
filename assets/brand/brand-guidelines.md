# Manual básico de marca — Happy Bee

Versión: 1.0.0  
Actualización: 2026-11-30

## Logotipos oficiales

Los archivos se obtuvieron del paquete `Manual de Marca Happy Bee.zip` proporcionado por el estudiante.

| Archivo | Uso en el proyecto |
|---|---|
| `logo/happy_bee_logo2.png` | Logotipo principal grande para pantalla de bienvenida y carga inicial |
| `logo/happ_bee_logo.png` | Logotipo compacto para encabezados, formularios y panel |
| `logo/happy_bee_round.png` | Variante redonda de referencia para iconos |
| `logo/happy_bee_white.png` | Variante blanca para fondos oscuros |

El widget `lib/widgets/app_logo.dart` centraliza la selección del logotipo. No se deben sustituir estas imágenes por el icono genérico de una abeja de Material.

## Paleta cromática principal

| Color | HEX | Uso |
|---|---|---|
| Amarillo Happy Bee | `#FEEF2F` | Identificador, acentos y elementos destacados |
| Azul principal | `#2773BA` | Títulos, botones primarios, enlaces y elementos gráficos |
| Azul medio | `#72A4D2` | Elementos secundarios y recursos visuales |
| Azul suave | `#98BBDE` | Fondos y materiales educativos |
| Celeste claro | `#CFE3F6` | Bordes y superficies suaves |
| Celeste muy claro | `#E1EEF9` | Tarjetas y fondos de apoyo |
| Azul casi blanco | `#EEF5FC` | Fondo general de la aplicación |
| Crema suave | `#FDFAD7` | Fondos cálidos y aplicaciones complementarias |

## Colores del logotipo

| Color | HEX |
|---|---|
| Amarillo Abeja | `#FCDA00` |
| Negro Franjas | `#231F20` |
| Celeste Alas | `#BAE4EF` |
| Celeste Oscuro Alas | `#6F9FAF` |
| Celeste Transparencia | `#EBF4F7` |

## Tipografías

- **Louis George Café Bold:** tipografía principal para títulos y comunicación corporativa. Está registrada como `LouisGeorgeCafe` y se aplica mediante `AppTextStyles.title` en encabezados y títulos de `AppBar`.
- **Heatwood:** tipografía secundaria para la palabra “Bee” y aplicaciones creativas. Está presente en los logotipos oficiales y registrada como `Heatwood` para materiales compatibles.
- El texto funcional y de lectura prolongada utiliza la fuente del sistema para conservar legibilidad y disponer de pesos regular, medio y negrita.

## Aplicación y contraste

- Botones azules: texto blanco.
- Fondos amarillos: texto Negro Franjas.
- Fondos celestes: texto Azul principal o Negro Franjas según contraste.
- No cambiar los colores del logotipo ni aplicarle sombras que dificulten su lectura.
- Mantener proporción original y espacio libre alrededor de cada logotipo.

## Material gráfico

- `assets/play-store/icon-512.png`: icono RGB de 512 × 512 píxeles, sin transparencia.
- Los iconos de `android/app/src/main/res/mipmap-*` se generaron desde la variante redonda en 48, 72, 96, 144 y 192 píxeles.

- `assets/play-store/feature-graphic-1024x500.png`: imagen destacada RGB de 1024 × 500 píxeles, compuesta con el logotipo oficial, la paleta y Louis George Café Bold.

El conjunto completo de capturas funcionales de Google Play se mantendrá como entregable posterior; las capturas actuales de bienvenida y registro sirven como evidencia de la identidad aplicada.
