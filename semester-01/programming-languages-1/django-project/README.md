# StudyDesk — Django: блог и менеджер задач

Python 3.10+. Создайте виртуальное окружение:

```bash
python -m venv .venv
```

Активация: Linux/macOS — `source .venv/bin/activate`; Windows CMD — `.venv\Scripts\activate`.

```bash
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

Откройте http://127.0.0.1:8000/ и зарегистрируйте аккаунт. После входа: /tasks/, /blog/, /api/tasks/, /api/posts/.
