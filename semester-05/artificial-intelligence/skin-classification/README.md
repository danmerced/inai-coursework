# Skin Disease Classification Using AI

[Презентация](proposal.pptx). Получите HAM10000 на разрешённых условиях и поместите файлы в `dataset/`. Не публикуйте клинические изображения.

```bash
python -m pip install -r requirements.txt
python demo.py
python train.py --metadata dataset/HAM10000_metadata.csv --images dataset --weights imagenet
streamlit run dashboard.py
```

[Результаты синтетического опыта](results.md). Модель на HAM10000 не обучена; медицинские метрики не получены. Не предназначено для диагностики или лечебных решений.
