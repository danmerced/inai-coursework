# Skin Disease Classification Using AI

Python 3. Демонстрация на синтетических данных:

```bash
python -m pip install -r requirements.txt
python demo.py
```

Для обучения получите HAM10000 на разрешённых условиях и распакуйте в `dataset/`:

```bash
python train.py --metadata dataset/HAM10000_metadata.csv --images dataset --weights imagenet
streamlit run dashboard.py
```

Готовая модель на HAM10000 не включена. Не используйте в медицинской диагностике и не публикуйте клинические изображения.
