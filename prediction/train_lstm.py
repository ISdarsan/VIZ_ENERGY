import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from supabase import create_client
from sklearn.preprocessing import MinMaxScaler
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import LSTM, Dense, Dropout

# --- 1. SUPABASE CONFIG ---
# Replace with your actual project credentials
URL = "https://lpsyjncpfgcekpvbkhpp.supabase.co"
KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxwc3lqbmNwZmdjZWtwdmJraHBwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzYwMjEwMzgsImV4cCI6MjA5MTU5NzAzOH0.sK6vdtqUTygGDf68tQmCJg83J1qON878Xk4lArvd2yA" 

supabase = create_client(URL, KEY)

def fetch_data():
    print("Fetching data from Supabase...")
    # Pulling the energy_logs table
    response = supabase.table("energy_logs").select("power, created_at").order("created_at").execute()
    data = response.data
    if not data:
        return None
    
    df = pd.DataFrame(data)
    # Convert power to float just in case
    df['power'] = df['power'].astype(float)
    return df[['power']].values

def prepare_data(data, look_back=10):
    # Normalize data between 0 and 1 (Crucial for LSTM performance)
    scaler = MinMaxScaler(feature_range=(0, 1))
    scaled_data = scaler.fit_transform(data)
    
    X, y = [], []
    for i in range(look_back, len(scaled_data)):
        X.append(scaled_data[i-look_back:i, 0])
        y.append(scaled_data[i, 0])
        
    return np.array(X), np.array(y), scaler

# --- 2. THE LSTM ARCHITECTURE ---
def build_model(input_shape):
    model = Sequential([
        # First LSTM layer with Dropout to prevent overfitting
        LSTM(units=50, return_sequences=True, input_shape=(input_shape, 1)),
        Dropout(0.2),
        # Second LSTM layer
        LSTM(units=50),
        Dropout(0.2),
        # Final output layer
        Dense(units=1) 
    ])
    model.compile(optimizer='adam', loss='mean_squared_error')
    return model

# --- 3. EXECUTION FLOW ---

# Fetch data from your calibrated ESP32 logs
raw_values = fetch_data()

if raw_values is not None and len(raw_values) > 20:
    # Prepare sequences (Using 10 past readings to predict the next 1)
    look_back_window = 10
    X_train, y_train, scaler = prepare_data(raw_values, look_back=look_back_window)
    
    # Reshape for LSTM: [samples, time_steps, features]
    X_train = np.reshape(X_train, (X_train.shape[0], X_train.shape[1], 1))

    # Build & Train
    model = build_model(X_train.shape[1])
    print(f"Training Viz Energy LSTM on {len(X_train)} samples...")
    
    history = model.fit(X_train, y_train, epochs=30, batch_size=16, verbose=1)
    
    # --- 4. SAVE THE MODEL ---
    model.save("viz_energy_model.h5")
    print("\nSUCCESS: Model saved as 'viz_energy_model.h5'")

    # --- 5. PLOT TRAINING PROGRESS ---
    plt.plot(history.history['loss'])
    plt.title('Viz Energy Model - Training Loss')
    plt.ylabel('Loss (MSE)')
    plt.xlabel('Epoch')
    plt.legend(['Train'], loc='upper right')
    plt.show()

else:
    print("ERROR: Not enough data in Supabase yet.")
    print(f"Current rows: {len(raw_values) if raw_values is not None else 0}")
    print("Keep your ESP32 running and toggling lights to build the dataset!")