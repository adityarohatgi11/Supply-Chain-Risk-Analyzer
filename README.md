# Geopolitical Risk Forecaster for Supply Chains

A sophisticated web application that quantifies geopolitical risk using AI/ML and econometric modeling to forecast its impact on global supply chains and commodity prices.

## Overview

This application combines natural language processing, time-series econometrics, and machine learning to provide real-time geopolitical risk assessment and predictive analytics for supply chain management. It processes global news data, economic indicators, and commodity prices to generate actionable insights for businesses operating in international markets.

## Key Features

- **Real-time Risk Scoring**: Quantifies geopolitical risk for 195+ countries using news sentiment analysis and economic indicators
- **Supply Chain Impact Forecasting**: Predicts how geopolitical events affect commodity prices and supply chain disruptions
- **Interactive Global Dashboard**: Visual risk mapping with country-specific analytics and trend analysis
- **Automated Data Pipeline**: Continuous collection and processing of news, economic, and financial data
- **Advanced Econometric Modeling**: Vector Autoregression (VAR) models for time-series forecasting
- **API Integration**: Connects with multiple data sources including GDELT, World Bank, and financial APIs

## Technology Stack

### Backend
- **Ruby on Rails 7**: Web framework and API endpoints
- **PostgreSQL**: Primary database for structured data storage
- **Redis**: Caching and session management
- **Sidekiq**: Background job processing for data ingestion and model training

### AI/ML & Data Science
- **Python 3**: Core data processing and machine learning
- **Hugging Face Transformers**: State-of-the-art NLP for sentiment analysis
- **Statsmodels**: Econometric modeling (VAR, time-series analysis)
- **scikit-learn**: Machine learning algorithms and data preprocessing
- **NLTK/spaCy**: Text processing and keyword extraction

### Frontend
- **Hotwire (Turbo + Stimulus)**: Modern Rails frontend framework
- **Chart.js**: Interactive data visualizations
- **Leaflet.js**: Interactive world maps for risk visualization
- **Bootstrap 5**: Responsive UI components

### Infrastructure
- **Heroku**: Cloud deployment platform
- **Docker**: Containerization for consistent environments
- **GitHub Actions**: CI/CD pipeline

## Architecture

The application follows a hybrid architecture where Ruby on Rails orchestrates data collection and user interactions, while Python handles all computationally intensive AI/ML tasks:

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Rails App     │    │   Sidekiq       │    │   Python        │
│   (Web Layer)   │◄──►│   (Background   │◄──►│   (AI/ML        │
│                 │    │    Jobs)        │    │    Engine)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   PostgreSQL    │    │     Redis       │    │   External      │
│   (Database)    │    │   (Cache/Queue) │    │   APIs          │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Data Sources

- **GDELT Project**: Global news monitoring and event extraction
- **World Bank API**: Economic indicators and development data
- **FRED (Federal Reserve)**: US and international economic data
- **Alpha Vantage**: Real-time commodity and financial market data
- **REST Countries**: Geographic and demographic country data

## Installation

### Prerequisites

- Ruby 3.2.2 or higher
- Python 3.8 or higher
- PostgreSQL 12 or higher
- Redis 6 or higher
- Node.js 16 or higher

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/geopolitical-risk-forecaster.git
   cd geopolitical-risk-forecaster
   ```

2. **Install Ruby dependencies**
   ```bash
   bundle install
   ```

3. **Setup Python environment**
   ```bash
   cd python_scripts
   python3 -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   cd ..
   ```

4. **Configure database**
   ```bash
   rails db:create
   rails db:migrate
   ```

5. **Install JavaScript dependencies**
   ```bash
   yarn install
   ```

6. **Setup environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your API keys and configuration
   ```

7. **Start the application**
   ```bash
   # Terminal 1: Start Rails server
   rails server
   
   # Terminal 2: Start Sidekiq workers
   bundle exec sidekiq
   
   # Terminal 3: Start Redis (if not running)
   redis-server
   ```

## Usage

### Dashboard
Access the main dashboard at `http://localhost:3000` to view:
- Global risk map with country-by-country risk scores
- Real-time risk trends and alerts
- Commodity price forecasts
- Supply chain impact analysis

### API Endpoints
- `GET /api/v1/countries` - List all countries with current risk scores
- `GET /api/v1/countries/:id` - Detailed country risk analysis
- `GET /api/v1/commodities` - Commodity price data and forecasts
- `GET /api/v1/forecasts` - Risk and price forecasts

### Background Jobs
The application runs several automated background jobs:
- **NewsIngestionWorker**: Daily collection of global news data
- **EconomicDataWorker**: Monthly collection of economic indicators
- **RiskCalculationWorker**: Daily risk score computation
- **ForecastWorker**: Daily commodity price forecasting

## Development

### Project Structure
```
geopolitical-risk-forecaster/
├── app/                    # Rails application code
│   ├── controllers/        # Web controllers
│   ├── models/            # Database models
│   ├── workers/           # Sidekiq background jobs
│   └── javascript/        # Frontend JavaScript
├── python_scripts/        # Python AI/ML code
│   ├── venv/             # Python virtual environment
│   ├── calculate_risk.py  # Risk score calculation
│   └── forecast_impact.py # Commodity price forecasting
├── lib/api_clients/       # External API integrations
└── config/               # Application configuration
```

### Testing
```bash
# Rails tests
bundle exec rspec

# Python tests
cd python_scripts
python -m pytest

# Integration tests
bundle exec cucumber
```

### Code Quality
```bash
# Ruby linting
bundle exec rubocop

# Python linting
cd python_scripts
flake8 .
```

## Deployment

### Heroku Deployment
1. Create a new Heroku app
2. Add PostgreSQL and Redis add-ons
3. Configure environment variables
4. Deploy using Git

```bash
heroku create your-app-name
heroku addons:create heroku-postgresql:mini
heroku addons:create heroku-redis:mini
git push heroku main
```

### Environment Variables
Required environment variables:
- `GDELT_API_KEY`: GDELT Project API key
- `WORLD_BANK_API_KEY`: World Bank API key
- `ALPHA_VANTAGE_API_KEY`: Alpha Vantage API key
- `DATABASE_URL`: PostgreSQL connection string
- `REDIS_URL`: Redis connection string

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- GDELT Project for global news data
- World Bank for economic indicators
- Hugging Face for pre-trained NLP models
- The Rails and Python communities for excellent documentation

## Contact

For questions or support, please open an issue on GitHub or contact the development team.

---

**Note**: This application is designed for educational and research purposes. Risk scores and forecasts should not be used as the sole basis for investment or business decisions.
