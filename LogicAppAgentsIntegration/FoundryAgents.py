# ------------------------------------
# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.
# ------------------------------------

import os
import requests
from pathlib import Path
from azure.identity import DefaultAzureCredential
from dotenv import load_dotenv, set_key
load_dotenv()


def create_foundry_agent():
    """Create an AI Foundry Agent for Logic App integration using OpenAI Assistants API."""
    # Get Azure token
    credential = DefaultAzureCredential()
    token = credential.get_token("https://cognitiveservices.azure.com/.default")
    
    # Use OpenAI Assistants API endpoint
    endpoint = "https://lafoundry57ft.openai.azure.com/openai/assistants?api-version=2024-05-01-preview"
    
    headers = {
        "Authorization": f"Bearer {token.token}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "model": os.environ["MODEL_DEPLOYMENT_NAME"],
        "name": "LogicApp-FoundryAgent",
        "instructions": (
            "You are a helpful AI agent that runs on a 24-hour schedule "
            "via Azure Logic Apps. Your role is to perform scheduled "
            "analysis, monitoring, and provide insights on system status. "
            "When triggered, analyze current conditions and provide "
            "actionable recommendations."
        )
    }
    
    # Create assistant
    response = requests.post(endpoint, headers=headers, json=payload)
    response.raise_for_status()
    agent_data = response.json()
    agent_id = agent_data.get('id')
    
    # Create thread
    thread_endpoint = "https://lafoundry57ft.openai.azure.com/openai/threads?api-version=2024-05-01-preview"
    thread_response = requests.post(thread_endpoint, headers=headers, json={})
    thread_response.raise_for_status()
    thread_data = thread_response.json()
    thread_id = thread_data.get('id')
    
    print(f"Created assistant, assistant ID: {agent_id}")
    print(f"Created thread, thread ID: {thread_id}")
    
    return agent_id, thread_id


if __name__ == "__main__":
    # Create the agent and add ID to .env for Logic App configuration
    agent_id, thread_id = create_foundry_agent()
    print("Agent created successfully.")

    env_path = Path(".") / ".env"
    env_path.touch(exist_ok=True)

    set_key(env_path, "AGENT_ID", f"{agent_id}")
    set_key(env_path, "THREAD_ID", f"{thread_id}")
    print(f"Agent ID has been added to env file: {agent_id}")
    print(f"Thread ID has been added to env file: {thread_id}")
