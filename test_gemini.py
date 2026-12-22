from dotenv import load_dotenv
from google import genai
import os
import time

load_dotenv()

client = genai.Client(
    api_key=os.getenv("GEMINI_API_KEY")
)

models = [
    "models/gemini-3.6-flash",
    "models/gemini-3.5-flash-lite"
]

for model in models:
    try:
        print(f"\nTrying {model}...")

        response = client.models.generate_content(
            model=model,
            contents="Explain e-commerce revenue attribution in two sentences."
        )

        print("\nSUCCESS!")
        print(response.text)
        break

    except Exception as error:
        print(f"Failed: {type(error).__name__}: {error}")
        time.sleep(3)
else:
    print("\nBoth models are currently unavailable.")