#!/usr/bin/env python3
"""
Geopolitical Risk Forecasting Model
Uses VAR (Vector Autoregression) models to forecast commodity prices
based on geopolitical risk scores and economic indicators.
"""

import os
import sys
import psycopg2
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import matplotlib.pyplot as plt
import seaborn as sns
from statsmodels.tsa.vector_ar.var_model import VAR
from statsmodels.tsa.stattools import adfuller
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, mean_absolute_error
from dotenv import load_dotenv
import logging
import warnings
warnings.filterwarnings('ignore')

# Set up logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Load environment variables
load_dotenv()

class GeopoliticalForecaster:
    def __init__(self):
        self.db_connection = self.get_db_connection()
        self.scaler = StandardScaler()
        
    def get_db_connection(self):
        """Establish database connection"""
        try:
            conn = psycopg2.connect(
                host=os.getenv('DB_HOST', 'localhost'),
                database=os.getenv('DB_NAME', 'ruby_project_development'),
                user=os.getenv('DB_USER', os.getenv('USER')),
                password=os.getenv('DB_PASSWORD', ''),
                port=os.getenv('DB_PORT', '5432')
            )
            return conn
        except Exception as e:
            logger.error(f"Database connection error: {e}")
            sys.exit(1)
    
    def get_risk_scores_data(self):
        """Get historical risk scores data"""
        query = """
        SELECT 
            rs.date,
            c.name as country_name,
            rs.score as risk_score
        FROM risk_scores rs
        JOIN countries c ON rs.country_id = c.id
        WHERE rs.date >= %s
        ORDER BY rs.date, c.name
        """
        
        # Get data from 30 days ago
        start_date = datetime.now() - timedelta(days=30)
        
        try:
            df = pd.read_sql_query(query, self.db_connection, params=(start_date,))
            return df
        except Exception as e:
            logger.error(f"Error fetching risk scores: {e}")
            return pd.DataFrame()
    
    def get_economic_data(self):
        """Get economic indicators data"""
        query = """
        SELECT 
            ed.year,
            c.name as country_name,
            ed.indicator,
            ed.value
        FROM economic_data ed
        JOIN countries c ON ed.country_id = c.id
        WHERE ed.year >= %s
        ORDER BY ed.year, c.name, ed.indicator
        """
        
        # Get data from 5 years ago
        start_year = datetime.now().year - 5
        
        try:
            df = pd.read_sql_query(query, self.db_connection, params=(start_year,))
            return df
        except Exception as e:
            logger.error(f"Error fetching economic data: {e}")
            return pd.DataFrame()
    
    def create_synthetic_commodity_data(self, risk_df):
        """
        Create synthetic commodity price data based on risk scores
        In a real application, this would be replaced with actual commodity price data
        """
        if risk_df.empty:
            return pd.DataFrame()
        
        # Create synthetic commodity prices that correlate with risk scores
        dates = risk_df['date'].unique()
        commodities = ['Oil', 'Gold', 'Wheat', 'Copper', 'Natural_Gas']
        
        synthetic_data = []
        base_prices = {'Oil': 70, 'Gold': 1800, 'Wheat': 600, 'Copper': 8000, 'Natural_Gas': 3}
        
        for date in dates:
            # Get average risk score for this date
            avg_risk = risk_df[risk_df['date'] == date]['risk_score'].mean()
            
            for commodity in commodities:
                # Create price that's inversely related to risk (higher risk = higher commodity prices)
                base_price = base_prices[commodity]
                risk_factor = 1 + (avg_risk - 50) * 0.02  # Scale risk to price impact
                noise = np.random.normal(0, 0.05)  # Add some random noise
                
                price = base_price * risk_factor * (1 + noise)
                
                synthetic_data.append({
                    'date': date,
                    'commodity': commodity,
                    'price': price
                })
        
        return pd.DataFrame(synthetic_data)
    
    def prepare_var_data(self, risk_df, commodity_df):
        """Prepare data for VAR model"""
        if risk_df.empty or commodity_df.empty:
            logger.warning("Insufficient data for VAR model")
            return pd.DataFrame()
        
        # Pivot risk scores to have countries as columns
        risk_pivot = risk_df.pivot(index='date', columns='country_name', values='risk_score')
        risk_pivot.columns = [f'risk_{col}' for col in risk_pivot.columns]
        
        # Pivot commodity prices to have commodities as columns
        commodity_pivot = commodity_df.pivot(index='date', columns='commodity', values='price')
        commodity_pivot.columns = [f'price_{col}' for col in commodity_pivot.columns]
        
        # Combine the data
        combined_df = pd.concat([risk_pivot, commodity_pivot], axis=1)
        combined_df = combined_df.dropna()
        
        return combined_df
    
    def check_stationarity(self, series, series_name):
        """Check if time series is stationary using Augmented Dickey-Fuller test"""
        try:
            result = adfuller(series.dropna())
            logger.info(f"{series_name}: ADF Statistic = {result[0]:.4f}, p-value = {result[1]:.4f}")
            return result[1] < 0.05  # Stationary if p-value < 0.05
        except Exception as e:
            logger.error(f"Error checking stationarity for {series_name}: {e}")
            return False
    
    def make_stationary(self, df):
        """Make time series stationary by differencing"""
        stationary_df = df.copy()
        
        for column in df.columns:
            if not self.check_stationarity(df[column], column):
                # Take first difference
                stationary_df[column] = df[column].diff()
                logger.info(f"Applied differencing to {column}")
        
        return stationary_df.dropna()
    
    def fit_var_model(self, data):
        """Fit VAR model to the data"""
        if data.empty or len(data) < 10:
            logger.warning("Insufficient data points for VAR model")
            return None
        
        try:
            # Fit VAR model
            model = VAR(data)
            
            # Select optimal lag order
            lag_order = model.select_order(maxlags=min(5, len(data)//3))
            optimal_lags = lag_order.aic
            
            logger.info(f"Optimal lag order: {optimal_lags}")
            
            # Fit the model with optimal lags
            fitted_model = model.fit(optimal_lags)
            
            return fitted_model
        except Exception as e:
            logger.error(f"Error fitting VAR model: {e}")
            return None
    
    def generate_forecasts(self, model, data, steps=7):
        """Generate forecasts using the fitted VAR model"""
        if model is None or data.empty:
            return pd.DataFrame()
        
        try:
            # Generate forecasts
            forecast = model.forecast(data.values[-model.k_ar:], steps=steps)
            
            # Create forecast dataframe
            forecast_dates = pd.date_range(
                start=data.index[-1] + timedelta(days=1),
                periods=steps,
                freq='D'
            )
            
            forecast_df = pd.DataFrame(
                forecast,
                index=forecast_dates,
                columns=data.columns
            )
            
            return forecast_df
        except Exception as e:
            logger.error(f"Error generating forecasts: {e}")
            return pd.DataFrame()
    
    def save_commodity_prices(self, commodity_df):
        """Save synthetic commodity prices to the commodity_prices table"""
        if commodity_df.empty:
            logger.info("No commodity prices to save")
            return
        try:
            # Get country name to ID mapping
            cursor = self.db_connection.cursor()
            cursor.execute("SELECT id, name FROM countries")
            country_map = {name: cid for cid, name in cursor.fetchall()}
            for _, row in commodity_df.iterrows():
                country_id = None
                # Try to infer country from risk_df if possible (for now, use all countries for all commodities)
                # For synthetic data, just assign to United States (id=1) for demo, or extend as needed
                country_id = country_map.get('United States', 1)
                cursor.execute("""
                    INSERT INTO commodity_prices (country_id, commodity, price, date, created_at, updated_at)
                    VALUES (%s, %s, %s, %s, NOW(), NOW())
                    ON CONFLICT (country_id, commodity, date)
                    DO UPDATE SET price = EXCLUDED.price, updated_at = EXCLUDED.updated_at
                """, (country_id, row['commodity'], float(row['price']), row['date']))
            self.db_connection.commit()
            cursor.close()
            logger.info(f"Saved {len(commodity_df)} commodity price records")
        except Exception as e:
            logger.error(f"Error saving commodity prices: {e}")
    
    def save_forecasts(self, forecasts):
        """Save forecasts to database"""
        if forecasts.empty:
            logger.info("No forecasts to save")
            return
        try:
            cursor = self.db_connection.cursor()
            # Insert forecasts
            for date, row in forecasts.iterrows():
                for variable, value in row.items():
                    cursor.execute("""
                        INSERT INTO forecasts (forecast_date, variable_name, forecast_value, created_at, updated_at)
                        VALUES (%s, %s, %s, NOW(), NOW())
                        ON CONFLICT (forecast_date, variable_name) 
                        DO UPDATE SET forecast_value = EXCLUDED.forecast_value, updated_at = EXCLUDED.updated_at
                    """, (date.date(), variable, float(value)))
            self.db_connection.commit()
            cursor.close()
            logger.info(f"Saved {len(forecasts)} forecast records")
        except Exception as e:
            logger.error(f"Error saving forecasts: {e}")
    
    def calculate_model_accuracy(self, model, data):
        """Calculate model accuracy metrics"""
        if model is None or data.empty:
            return {}
        
        try:
            # Generate in-sample forecasts
            fitted_values = model.fittedvalues
            actual_values = data.iloc[model.k_ar:]
            
            # Calculate metrics for each variable
            metrics = {}
            for column in data.columns:
                if column in fitted_values.columns:
                    actual = actual_values[column].dropna()
                    fitted = fitted_values[column].dropna()
                    
                    # Align the series
                    min_len = min(len(actual), len(fitted))
                    actual = actual.iloc[:min_len]
                    fitted = fitted.iloc[:min_len]
                    
                    mse = mean_squared_error(actual, fitted)
                    mae = mean_absolute_error(actual, fitted)
                    
                    metrics[column] = {
                        'mse': mse,
                        'mae': mae,
                        'rmse': np.sqrt(mse)
                    }
            
            return metrics
        except Exception as e:
            logger.error(f"Error calculating model accuracy: {e}")
            return {}
    
    def run_forecasting(self):
        """Main forecasting pipeline"""
        logger.info("Starting geopolitical risk forecasting")
        
        # Get data
        risk_df = self.get_risk_scores_data()
        logger.info(f"Retrieved {len(risk_df)} risk score records")
        
        if risk_df.empty:
            logger.warning("No risk score data available")
            return
        
        # Create synthetic commodity data
        commodity_df = self.create_synthetic_commodity_data(risk_df)
        logger.info(f"Created {len(commodity_df)} synthetic commodity price records")
        
        # Save synthetic commodity prices to DB
        self.save_commodity_prices(commodity_df)
        
        # Prepare data for VAR model
        var_data = self.prepare_var_data(risk_df, commodity_df)
        logger.info(f"Prepared VAR dataset with {len(var_data)} observations and {len(var_data.columns)} variables")
        
        if var_data.empty:
            logger.warning("No data available for VAR model")
            return
        
        # Make data stationary
        stationary_data = self.make_stationary(var_data)
        logger.info(f"Processed stationary data with {len(stationary_data)} observations")
        
        # Fit VAR model
        model = self.fit_var_model(stationary_data)
        
        if model is None:
            logger.warning("Failed to fit VAR model")
            return
        
        # Calculate model accuracy
        accuracy_metrics = self.calculate_model_accuracy(model, stationary_data)
        logger.info("Model accuracy metrics:")
        for variable, metrics in accuracy_metrics.items():
            logger.info(f"  {variable}: RMSE={metrics['rmse']:.4f}, MAE={metrics['mae']:.4f}")
        
        # Generate forecasts
        forecasts = self.generate_forecasts(model, stationary_data, steps=7)
        logger.info(f"Generated {len(forecasts)} days of forecasts")
        
        # Save forecasts
        self.save_forecasts(forecasts)
        
        # Print forecast summary
        if not forecasts.empty:
            logger.info("Forecast Summary (next 7 days):")
            for column in forecasts.columns:
                if 'price_' in column:
                    commodity = column.replace('price_', '')
                    avg_forecast = forecasts[column].mean()
                    logger.info(f"  {commodity}: Average forecasted change = {avg_forecast:.4f}")
        
        self.db_connection.close()
        logger.info("Forecasting completed successfully")

if __name__ == "__main__":
    forecaster = GeopoliticalForecaster()
    forecaster.run_forecasting() 