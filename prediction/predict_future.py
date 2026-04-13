import numpy as np
import pandas as pd
import time
from supabase import create_client
from tensorflow.keras.models import load_model
from sklearn.preprocessing import MinMaxScaler

# --- 1. CONFIGURATION ---
URL = "https://lpsyjncpfgcekpvbkhpp.supabase.co"
KEY = "YOUR_SUPABASE_ANON_KEY" # Replace with your actual key
UNIT_RATE = 6.50 # ₹ per kWh (Standard KSEB rate)

supabase = create_client(URL, KEY)

# --- 2. LOAD AI MODEL ---
print("Loading Viz Energy LSTM Brain...")
model = load_model("viz_energy_model.h5")
scaler = MinMaxScaler(feature_range=(0, 1))

def get_latest_data(look_back=10):
    response = supabase.table("energy_logs").select("power").order("created_at", desc=True).limit(look_back).execute()
    data = response.data
    if len(data) < look_back:
        return None
    df = pd.DataFrame(data[::-1])
    return df[['power']].values

def calculate_financials(predicted_w):
    # Daily Forecast (24 hrs)
    daily_kwh = (predicted_w * 24) / 1000
    daily_cost = daily_kwh * UNIT_RATE
    # Monthly Forecast (30 days)
    monthly_bill = daily_cost * 30
    return round(daily_cost, 2), round(monthly_bill, 2)

def generate_smart_tip(wattage, monthly_bill):
    if wattage == 0:
        return "System Idle. Excellent energy management!"
    elif wattage > 15:
        return f"High Usage! Running both lights will cost ~₹{monthly_bill} this month. Turn one off to save ₹45."
    elif wattage > 0 and wattage <= 10:
        return "Efficient usage detected. You are currently on the lowest billing tier."
    else:
        return "Tip: Keep your ESP32 running to improve AI prediction accuracy."

def run_prediction_engine():
    recent_power = get_latest_data(look_back=10)
    
    if recent_power is not None:
        # Pre-process
        scaler.fit([[0], [25]]) 
        scaled_input = scaler.transform(recent_power)
        reshaped_input = np.reshape(scaled_input, (1, 10, 1))
        
        # AI Prediction
        prediction_scaled = model.predict(reshaped_input, verbose=0)
        predicted_wattage = scaler.inverse_transform(prediction_scaled)[0][0]
        if predicted_wattage < 0.2: predicted_wattage = 0 
        
        # Financials & Tips
        daily_cost, monthly_bill = calculate_financials(predicted_wattage)
        tip = generate_smart_tip(predicted_wattage, monthly_bill)
        
        # Push to Supabase
        supabase.table("predictions").insert({
            "predicted_power": float(predicted_wattage),
            "daily_forecast_cost": float(daily_cost),
            "monthly_forecast_bill": float(monthly_bill),
            "saving_tip": tip,
            "device_id": "device_001"
        }).execute()
        
        print("-" * 50)
        print(f"POWER: {recent_power[-1][0]}W | PREDICTED: {predicted_wattage:.2f}W")
        print(f"FINANCIALS: Daily ₹{daily_cost} | Monthly ₹{monthly_bill}")
        print(f"AI TIP: {tip}")
    else:
        print("Waiting for more logs from ESP32...")

# --- 3. MAIN LOOP ---
print("Viz Energy Smart Billing & Advice Engine Active...")
while True:
    try:
        run_prediction_engine()
    except Exception as e:
        print(f"Error: {e}")
    
    time.sleep(5)