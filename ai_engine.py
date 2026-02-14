import os
from openai import OpenAI

# Crear cliente OpenAI
client = OpenAI()

def responder(texto):
    try:
        response = client.chat.completions.create(
            model="gpt-4o-mini",  # modelo barato y rápido
            messages=[
                {"role": "system", "content": "Eres Scout IA, un asistente útil y amable creado por Marco."},
                {"role": "user", "content": texto}
            ]
        )

        return response.choices[0].message.content

    except Exception as e:
        print("❌ Error en OpenAI:", e)
        return "Lo siento, tuve un problema conectando con mi cerebro digital 🤖"
