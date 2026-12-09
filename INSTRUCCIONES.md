# AutoTexs — configuración y publicación

1. En Supabase > Authentication > Users crea el usuario `dibonetti.lines@gmail.com` con una contraseña nueva y segura. No reutilices la contraseña que escribiste anteriormente en el chat.
2. Copia el UUID de ese usuario.
3. En `supabase/schema.sql`, reemplaza todas las apariciones de `ADMIN_UUID` por el UUID real y ejecuta el SQL completo en Supabase SQL Editor.
4. En `src/config.js`, pega la clave `sb_publishable_` en `SUPABASE_PUBLISHABLE_KEY`. La URL y correo ya están configurados.
5. Instala Node.js y ejecuta `npm install` y `npm run dev`.
6. Para publicar gratis, sube el proyecto a GitHub y conéctalo a Vercel. Build: `npm run build`; Output: `dist`.
7. En Supabase > Authentication > URL Configuration configura la URL pública de Vercel.

Nunca coloques una clave `sb_secret_` ni `service_role` en el navegador, en GitHub o en este proyecto.

## Alcance real de esta primera entrega
Incluye autenticación Supabase, panel responsive, clientes básicos, registro de servicios con impresión de comprobante, historial básico, agenda, promociones y búsqueda de tarjeta/sello si las tablas existen. La estructura SQL contempla varios vehículos y sellos con restricción de un sello por tarjeta por día. La creación y administración completa de vehículos y tarjetas físicas, estadísticas refinadas y respaldos automáticos deben ampliarse y probarse antes de uso operativo. Los respaldos automáticos dependen del plan y configuración de Supabase; exportación manual no está automatizada en esta versión.
