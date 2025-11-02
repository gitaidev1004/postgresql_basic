import joblib, os
_model_cache = {}

def load_model(path):
    if path in _model_cache:
        return _model_cache[path]
    if not os.path.exists(path) or os.path.getsize(path)==0:
        class Dummy:
            def predict(self, df):
                return [0.0]*len(df)
        _model_cache[path] = Dummy()
        return _model_cache[path]
    _model_cache[path] = joblib.load(path)
    return _model_cache[path]
