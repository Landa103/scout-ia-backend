from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

# Importamos tu función de IA desde el archivo ai_engine.py
# Asegúrate de que ai_engine.py y config.py estén en la misma carpeta.
from ai_engine import responder

# -------------------------
# MODELO DE DATOS
# -------------------------
class RequestData(BaseModel):
    texto: str

# -------------------------
# CREAR APP FASTAPI
# -------------------------
app = FastAPI(
    title="Scout IA Backend",
    description="API para procesar texto desde la app Flutter",
    version="1.0.0"
)

# -------------------------
# CONFIGURACIÓN CORS (Permite que Flutter conecte)
# -------------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En producción cambia esto por tu dominio real
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# -------------------------
# RUTA PRINCIPAL (Health Check)
# -------------------------
@app.get("/")
async def root():
    return {"mensaje": "¡Servidor Scout IA funcionando correctamente! ✅"}

# -------------------------
# RUTA DE PRUEBA
# -------------------------
@app.get("/test")
async def test():
    return {"msg": "Backend Scout IA operativo 😎"}

# -------------------------
# RUTA CHAT IA (Conectada a Flutter)
# -------------------------
# IMPORTANTE: La ruta debe ser "/analizar-texto" para coincidir con tu App Flutter
@app.post("/analizar-texto")
async def chat_endpoint(data: RequestData):
    try:
        # 1. Limpiamos el texto recibido
        texto_usuario = data.texto.strip()
        
        # 2. Validación simple
        if not texto_usuario:
            raise HTTPException(status_code=400, detail="El texto no puede estar vacío")

        print(f"📩 Recibido de Flutter: {texto_usuario}")

        # 3. Llamamos a OpenAI (función importada de ai_engine.py)
        respuesta_ia = responder(texto_usuario)

        print(f"🤖 Respondiendo: {respuesta_ia[:50]}...") # Log parcial para no saturar

        # 4. Devolvemos la respuesta en JSON
        return {"respuesta": respuesta_ia}

    except Exception as e:
        print(f"❌ Error en el servidor: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

# -------------------------
# EJECUTAR SERVIDOR
# -------------------------
if __name__ == "__main__":
    import uvicorn
    
    # Recuerda: host="0.0.0.0" es vital para que te escuche el celular
    uvicorn.run(
        "main:app", 
        host="0.0.0.0", 
        port=5000, 
        reload=True,
        log_level="info"
    )
