#!/usr/bin/env python3
"""
Sentiment Analysis Script for Geopolitical Risk Assessment
Analyzes news articles and calculates sentiment scores for risk assessment.
"""

import os
import sys
import psycopg2
import pandas as pd
import numpy as np
from textblob import TextBlob
from datetime import datetime, timedelta
import nltk
from dotenv import load_dotenv
import logging

# Set up logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Load environment variables
load_dotenv()

class SentimentAnalyzer:
    def __init__(self, target_date=None):
        """If target_date (YYYY-MM-DD) is supplied we only process articles for that date
        and we store risk_scores.date = target_date."""
        self.target_date = target_date
        if isinstance(self.target_date, str):
            self.target_date = datetime.strptime(self.target_date, "%Y-%m-%d").date()

        self.setup_nltk()
        self.db_connection = self.get_db_connection()
        
    def setup_nltk(self):
        """Download required NLTK data"""
        try:
            nltk.download('punkt', quiet=True)
            nltk.download('vader_lexicon', quiet=True)
            nltk.download('stopwords', quiet=True)
        except Exception as e:
            logger.warning(f"NLTK download warning: {e}")
    
    def get_db_connection(self):
        """Establish database connection"""
        try:
            # Use Rails database configuration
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
    
    def analyze_sentiment(self, text):
        """
        Analyze sentiment of text using TextBlob
        Returns sentiment score between -1 (negative) and 1 (positive)
        """
        if not text or text.strip() == "":
            return 0.0
        
        try:
            blob = TextBlob(text)
            # TextBlob polarity ranges from -1 to 1
            polarity = blob.sentiment.polarity
            return polarity
        except Exception as e:
            logger.error(f"Sentiment analysis error: {e}")
            return 0.0
    
    def calculate_risk_score(self, sentiment_score):
        """
        Convert sentiment score to risk score
        Negative sentiment = Higher risk
        Positive sentiment = Lower risk
        """
        # Invert sentiment: negative sentiment = higher risk
        # Scale from 0-100 where 100 is highest risk
        risk_score = ((-sentiment_score + 1) / 2) * 100
        return max(0, min(100, risk_score))  # Clamp between 0-100
    
    def get_unprocessed_articles(self):
        """Get articles that haven't been processed for sentiment (optionally for a single day)"""
        base_query = """
        SELECT id, title, content, country_id, published_at
        FROM articles 
        WHERE sentiment_score IS NULL
        """

        params = []
        if self.target_date:
            base_query += " AND DATE(published_at) = %s"
            params.append(self.target_date)

        base_query += " ORDER BY published_at DESC LIMIT 1000"

        query = base_query
        
        try:
            df = pd.read_sql_query(query, self.db_connection, params=params if params else None)
            return df
        except Exception as e:
            logger.error(f"Error fetching articles: {e}")
            return pd.DataFrame()
    
    def update_article_sentiment(self, article_id, sentiment_score):
        """Update article with sentiment score"""
        try:
            cursor = self.db_connection.cursor()
            cursor.execute(
                "UPDATE articles SET sentiment_score = %s WHERE id = %s",
                (sentiment_score, article_id)
            )
            self.db_connection.commit()
            cursor.close()
        except Exception as e:
            logger.error(f"Error updating article {article_id}: {e}")
    
    def process_articles(self):
        """Process all unprocessed articles for sentiment analysis"""
        articles = self.get_unprocessed_articles()
        
        if articles.empty:
            logger.info("No unprocessed articles found")
            return
        
        logger.info(f"Processing {len(articles)} articles for sentiment analysis")
        
        for index, article in articles.iterrows():
            # Combine title and content for analysis
            text_to_analyze = f"{article['title']} {article['content']}"
            
            # Analyze sentiment
            sentiment_score = self.analyze_sentiment(text_to_analyze)
            
            # Update database
            self.update_article_sentiment(article['id'], sentiment_score)
            
            if index % 10 == 0:
                logger.info(f"Processed {index + 1}/{len(articles)} articles")
        
        logger.info(f"Completed sentiment analysis for {len(articles)} articles")
    
    def calculate_country_risk_scores(self, days_back=7):
        """Calculate aggregated risk scores for each country"""
        reference_date = self.target_date or datetime.now().date()
        # cutoff is inclusive of reference_date
        cutoff_datetime = datetime.combine(reference_date, datetime.min.time()) - timedelta(days=days_back-1)

        cutoff_date = cutoff_datetime
        
        query = """
        SELECT 
            c.id as country_id,
            c.name as country_name,
            AVG(a.sentiment_score) as avg_sentiment,
            COUNT(a.id) as article_count
        FROM countries c
        JOIN articles a ON c.id = a.country_id
        WHERE a.sentiment_score IS NOT NULL
        AND a.published_at >= %s
        GROUP BY c.id, c.name
        HAVING COUNT(a.id) >= 3
        ORDER BY avg_sentiment ASC
        """
        
        try:
            cursor = self.db_connection.cursor()
            cursor.execute(query, (cutoff_date,))
            results = cursor.fetchall()
            
            risk_scores = []
            for result in results:
                country_id, country_name, avg_sentiment, article_count = result
                risk_score = self.calculate_risk_score(avg_sentiment)
                
                risk_scores.append({
                    'country_id': country_id,
                    'country_name': country_name,
                    'avg_sentiment': avg_sentiment,
                    'risk_score': risk_score,
                    'article_count': article_count
                })
            
            cursor.close()
            return risk_scores
            
        except Exception as e:
            logger.error(f"Error calculating country risk scores: {e}")
            return []
    
    def save_risk_scores(self, risk_scores):
        """Save calculated risk scores to database"""
        if not risk_scores:
            logger.info("No risk scores to save")
            return
        
        try:
            cursor = self.db_connection.cursor()
            today = self.target_date or datetime.now().date()
            
            for score_data in risk_scores:
                # Insert or update risk score for today
                cursor.execute("""
                    INSERT INTO risk_scores (country_id, score, date, created_at, updated_at)
                    VALUES (%s, %s, %s, %s, %s)
                    ON CONFLICT (country_id, date) 
                    DO UPDATE SET 
                        score = EXCLUDED.score,
                        updated_at = EXCLUDED.updated_at
                """, (
                    score_data['country_id'],
                    score_data['risk_score'],
                    today,
                    datetime.now(),
                    datetime.now()
                ))
            
            self.db_connection.commit()
            cursor.close()
            
            logger.info(f"Saved risk scores for {len(risk_scores)} countries")
            
        except Exception as e:
            logger.error(f"Error saving risk scores: {e}")
    
    def run(self):
        """Main execution method"""
        logger.info("Starting sentiment analysis and risk calculation")
        
        # Process articles for sentiment
        self.process_articles()
        
        # Calculate country risk scores
        risk_scores = self.calculate_country_risk_scores()
        
        # Save risk scores
        self.save_risk_scores(risk_scores)
        
        # Print summary
        if risk_scores:
            logger.info("Risk Score Summary:")
            for score in sorted(risk_scores, key=lambda x: x['risk_score'], reverse=True):
                logger.info(f"{score['country_name']}: {score['risk_score']:.1f} "
                           f"(sentiment: {score['avg_sentiment']:.3f}, "
                           f"articles: {score['article_count']})")
        
        self.db_connection.close()

if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Sentiment analysis & risk scoring")
    parser.add_argument("--date", dest="target_date", required=False, help="Process articles and store risk scores for the given date (YYYY-MM-DD)")

    args = parser.parse_args()

    analyzer = SentimentAnalyzer(target_date=args.target_date)
    analyzer.run() 