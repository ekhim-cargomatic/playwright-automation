import json
import os
from dotenv import load_dotenv

load_dotenv()

def load_config(env):
    path = f"config/{env}.json"
    with open(path) as f:
        return json.load(f)
