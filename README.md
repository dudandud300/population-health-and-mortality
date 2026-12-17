# Здоровье и смертность в Тверской области

**Python · R · ggplot2**

В 2003 году ожидаемая продолжительность жизни при рождении в Тверской области была на **3,75 года** ниже, чем в России. К 2022 году разрыв сократился до **2,70 года**.

![Ожидаемая продолжительность жизни при рождении в Тверской области и России с 2003 по 2022 год.](plots/ОПЖ_при_рождении.png)

А сколько лет можно прожить в хорошем здоровье? С 2019 по 2022 год оценка для мужчин в возрасте 15 лет снизилась с **28,83 до 27,20 года**, для женщин с **31,03 до 30,93 года**.

К хорошему здоровью отнес ответы «хорошее» и «очень хорошее». Сравнил две независимые выборки без весов.

[Смертность](mortality.docx) · [Здоровье](health.docx) · [Расчеты](analysis.Rmd)

Ожидаемое число лет в хорошем здоровье оценил по методу Салливана. [Отчет R Markdown в HTML](analysis.html)

**Данные** · [РосБРиС](https://www.nes.ru/research-main/research-centers/demogr/demogr-fermort-data) · [Росстат](https://rosstat.gov.ru/)

Исходные таблицы смертности доступны на [сайте РЭШ](https://www.nes.ru/research-main/research-centers/demogr/demogr-fermort-data), материалы обследований здоровья за 2019 и 2022 годы публикует [Росстат](https://rosstat.gov.ru/). Приложены [таблицы CSV](plot_data/) и [база SQLite](data/summary.sqlite). [Файлы и условия доступа](data/README.md)

<details>
<summary>Как повторить расчет</summary>

[Таблицы смертности](task1.ipynb) и [причины смерти](task2.ipynb) формируют [таблицы для графиков](plot_data/). Для повторной визуализации достаточно выполнить `Rscript plots.R`. [Анализ обследований](analysis.Rmd) использует t1life_tables.csv из plot_data и два SAV.

Из папки проекта выполните `python -m pip install -r requirements.txt`, затем `python -m jupyterlab`.

Пакеты R перечислены в [packages.txt](packages.txt). Для сборки отчета используйте RStudio с Pandoc и команду `rmarkdown::render("analysis.Rmd")` из папки проекта.

</details>

<details>
<summary>Источники данных и цитирование</summary>

**РосБРиС**

[Российская база данных по рождаемости и смертности](https://www.nes.ru/demogr-fermort-data). Центр демографических исследований Российской экономической школы, Москва, Россия.

Исходные файлы доступны у [Центра демографических исследований РЭШ](https://www.nes.ru/research-main/research-centers/demogr/demogr-fermort-data). [Условия использования](https://www.nes.ru/research-main/research-centers/demogr/demogr-fermort-agreement).

**Другие источники**

- [Росстат](https://rosstat.gov.ru/). Выборочное наблюдение состояния здоровья населения, 2019 и 2022 годы. Использованы анкеты для населения в возрасте от 15 лет.

</details>
