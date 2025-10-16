import joblib
import json

model_data = joblib.load('model.pkl')
rf_model = model_data['model']
scaler = model_data['scaler']
label_encoder = model_data['label_encoder']

def export_model_json(rf):
    trees = []
    for t_id, est in enumerate(rf.estimators_):
        tree_ = est.tree_
        nodes = []
        for i in range(tree_.node_count):
            nodes.append({
                "id": int(i),
                "feature": int(tree_.feature[i]),
                "threshold": float(tree_.threshold[i]),
                "left_child": int(tree_.children_left[i]) if tree_.children_left[i] != -1 else -1,
                "right_child": int(tree_.children_right[i]) if tree_.children_right[i] != -1 else -1,
                "value": [float(x) for x in tree_.value[i][0]],
                "n_samples": int(tree_.n_node_samples[i])
            })
        trees.append({
            "tree_id": t_id,
            "nodes": nodes,
            "n_classes": rf.n_classes_
        })
    out = {
        "n_estimators": rf.n_estimators,
        "n_features": rf.n_features_in_,
        "n_classes": rf.n_classes_,
        "trees": trees
    }
    with open('model.json', 'w') as f:
        json.dump(out, f)
    print("Wrote model.json")

export_model_json(rf_model)

with open('scaler.json', 'w') as f:
    json.dump({
        "mean": scaler.mean_.tolist(),
        "scale": scaler.scale_.tolist(),
        "var": scaler.var_.tolist(),
        "n_features": scaler.mean_.shape[0]
    }, f)
print("Wrote scaler.json")

with open('labels.json', 'w') as f:
    json.dump({
        "classes": label_encoder.classes_.tolist(),
        "n_classes": len(label_encoder.classes_)
    }, f)
print("Wrote labels.json")
