import requests

response = requests.get("https://httpbin.org/get", timeout=10)
response.raise_for_status()
print("Status:", response.status_code)
print("Origin:", response.json().get("origin"))
