import os
from openai import OpenAI

client = OpenAI(api_key=os.environ.get("OPENAI_API_KEY"))

def responder(texto):
    try:
        response = client.chat.completions.create(
            # CORRECCIÓN: El nombre correcto es "gpt-4o-mini"
            model="gpt-4o-mini", 
            messages=[
                {"role": "system", "content": "Eres Scout IA, un asistente útil y amable creado por Marco."},
                {"role": "user", "content": texto}
            ]
        )
        return response.choices[0].message.content
    
    except Exception as e:
        print(f"Error en OpenAI: {e}")
        return "Lo siento, tuve un problema conectando con mi cerebro digital. Intenta de nuevo."