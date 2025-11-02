# preprocessing_pipeline.py
# End-to-end preprocessing: load, handle missing, outliers, scaling, train/test split, save CSV and to DB
# Usage: python preprocessing_pipeline.py
import os
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, MinMaxScaler
import joblib
from sqlalchemy import create_engine

DSN = os.getenv('AI_DB_URL', "postgresql+psycopg2://postgres:yourpassword@localhost:5432/ai_project")
engine = create_engine(DSN)

def load_data():
    return pd.read_sql("SELECT * FROM vw_training_data;", engine)

def handle_missing(df):
    # simple strategies: numerical -> mean, categorical -> 'Unknown'
    num_cols = df.select_dtypes(include=['number']).columns.tolist()
    for c in num_cols:
        df[c] = df[c].fillna(df[c].mean())
    return df

def remove_outliers_iqr(df, col, factor=1.5):
    Q1 = df[col].quantile(0.25)
    Q3 = df[col].quantile(0.75)
    IQR = Q3 - Q1
    lower = Q1 - factor * IQR
    upper = Q3 + factor * IQR
    return df[(df[col] >= lower) & (df[col] <= upper)]

def scale_features(X_train, X_test, method='standard'):
    if method == 'standard':
        scaler = StandardScaler()
    else:
        scaler = MinMaxScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    return X_train_scaled, X_test_scaled, scaler

def pipeline(save_csv=True):
    df = load_data()
    print('Initial rows:', len(df))
    df = handle_missing(df)
    print('After missing handling:', len(df))
    # drop rows where label is null
    df = df.dropna(subset=['label'])
    # simple outlier removal on purchase_amount if exists
    if 'purchase_amount' in df.columns:
        df = remove_outliers_iqr(df, 'purchase_amount', factor=1.5)
        print('After outlier removal:', len(df))
    features = [c for c in df.columns if c not in ('entity_id','label')]
    X = df[features]
    y = df['label']
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    X_train_s, X_test_s, scaler = scale_features(X_train, X_test, method='standard')
    # Save scaler
    joblib.dump(scaler, 'scaler.joblib')
    # Save CSVs
    if save_csv:
        pd.DataFrame(X_train_s, columns=features).to_csv('X_train.csv', index=False)
        pd.DataFrame(X_test_s, columns=features).to_csv('X_test.csv', index=False)
        pd.DataFrame(y_train).to_csv('y_train.csv', index=False)
        pd.DataFrame(y_test).to_csv('y_test.csv', index=False)
    # Optionally write processed data back to DB table for downstream training
    train_df = pd.DataFrame(X_train_s, columns=features)
    train_df['label'] = y_train.values
    train_df.to_sql('training_processed', engine, if_exists='replace', index=False)
    print('Pipeline finished. Processed training rows:', len(train_df))

if __name__ == '__main__':
    pipeline()
