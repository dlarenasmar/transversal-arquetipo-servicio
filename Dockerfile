# -------------------------------------------------------------
# ETAPA 1: BUILDER - Compila el código de TypeScript a JavaScript
# -------------------------------------------------------------
    FROM node:20-alpine AS builder

    # Establece el directorio de trabajo dentro del contenedor
    WORKDIR /app
    
    # Copia los archivos de definición de dependencias
    COPY package.json package-lock.json ./
    
    # Instala las dependencias de producción y de desarrollo
    # La opción --only=production se usa más adelante. Aquí necesitamos todas.
    RUN npm install
    
    # Copia el código fuente del proyecto
    COPY . .
    
    # Compila la aplicación NestJS. Esto crea la carpeta 'dist/'
    RUN npm run build
    
    # -------------------------------------------------------------
    # ETAPA 2: PRODUCCIÓN - Imagen pequeña y segura para ejecución
    # -------------------------------------------------------------
    FROM node:20-alpine AS production
    
    # Establece el directorio de trabajo
    WORKDIR /app
    
    # Configuración: solo usa la variable de entorno NODE_ENV=production
    ENV NODE_ENV=production
    
    # Copia SÓLO el package.json para instalar solo las dependencias de producción
    COPY package.json ./
    
    # Instala SOLO las dependencias de producción (más rápido y más pequeño)
    RUN npm install --only=production
    
    # Copia los archivos compilados de la etapa 'builder'
    # Esto incluye los archivos JavaScript en /dist y los archivos estáticos necesarios
    COPY --from=builder /app/dist ./dist
    
    # Si usas archivos de configuración externos (ej. /src/.env), cópialos aquí:
    # COPY --from=builder /app/.env ./
    
    # Expone el puerto por defecto de NestJS (o el que uses)
    EXPOSE 3000
    
    # Comando para ejecutar la aplicación compilada
    # Importante: Ejecutar el archivo JavaScript compilado, no el ts-node
    CMD [ "node", "dist/main" ]