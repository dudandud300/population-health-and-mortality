library(ggplot2)
library(tidyr)

# Настройки
data_dir <- "plot_data"
figure_dir <- "plots"
compare_years <- c(2003, 2019, 2022)
font_size <- 12
figure_width <- 12
colors <- c("Тверская область" = "#B45336", "Россия" = "#28678A")
causes <- c("Кровообращение", "Новообразования", "Внешние причины",
            "Дыхание и COVID-19", "Пищеварение", "Инфекции", "Прочие")
cause_titles <- c("Смертность от болезней системы кровообращения",
                  "Смертность от новообразований",
                  "Смертность от внешних причин",
                  "Смертность от болезней органов дыхания и COVID-19",
                  "Смертность от болезней органов пищеварения",
                  "Смертность от инфекций",
                  "Смертность от прочих причин")

theme_set(theme_minimal(base_size = font_size, base_family = "sans") +
            theme(legend.position = "bottom", panel.grid.minor = element_blank(),
                  plot.title = element_text(face = "bold"),
                  plot.caption = element_text(hjust = 0, color = "grey40")))
dir.create(figure_dir, showWarnings = FALSE, recursive = TRUE)

# Читаем таблицу и подписываем регионы и пол
read_table <- function(name) {
  d <- read.csv(file.path(data_dir, paste0(name, ".csv")),
                fileEncoding = "UTF-8-BOM")
  d$Reg <- factor(d$Reg, c(1128, 1100), c("Тверская область", "Россия"))
  d$Sex <- factor(d$Sex, c("M", "F", "B"), c("Мужчины", "Женщины", "Оба пола"))
  if ("cause_group" %in% names(d)) d$cause_group <- factor(d$cause_group, causes)
  d
}

indicators <- read_table("t1indicators")
mortality <- read_table("t2standardized")
preventable <- read_table("t2pmr")
lost_years <- read_table("t2syll")
ill_defined <- read_table("t2ill_defined_share")

# Один рисунок сохраняется в двух форматах.
save_plot <- function(p, name, height = 5) {
  print(p)
  ggsave(paste0(name, ".png"), path = figure_dir, plot = p,
         width = figure_width, height = height, dpi = 300, bg = "white")
  ggsave(paste0(name, ".pdf"), path = figure_dir, plot = p,
         width = figure_width, height = height, device = cairo_pdf, bg = "white")
}

# TASK 1. Показатели таблиц смертности
metric_titles <- c(e0 = "Ожидаемая продолжительность жизни при рождении",
                   q0_per_1000 = "Вероятность смерти до 1 года",
                   q0_5_per_1000 = "Вероятность смерти до 5 лет",
                   q15_60_percent = "Вероятность смерти в возрасте 15–59 лет",
                   e60 = "Ожидаемая продолжительность жизни в 60 лет")
metric_units <- c(e0 = "Лет", q0_per_1000 = "На 1000 родившихся",
                  q0_5_per_1000 = "На 1000 родившихся",
                  q15_60_percent = "% доживших до 15 лет", e60 = "Лет")
metric_files <- c(e0 = "ОПЖ_при_рождении",
                  q0_per_1000 = "Вероятность_смерти_до_1_года",
                  q0_5_per_1000 = "Вероятность_смерти_до_5_лет",
                  q15_60_percent = "Вероятность_смерти_в_15–59_лет",
                  e60 = "ОПЖ_в_60_лет")

for (metric in names(metric_titles)) {
  p <- ggplot(indicators, aes(Year, .data[[metric]], color = Reg, linetype = Reg)) +
    geom_line(linewidth = 1) +
    facet_wrap(~ Sex, nrow = 1) +
    scale_color_manual(values = colors) +
    labs(title = metric_titles[[metric]], subtitle = "2003–2022 гг.",
         x = NULL, y = metric_units[[metric]], color = NULL, linetype = NULL)
  save_plot(p, metric_files[[metric]])
}

# Разрыв ОПЖ между женщинами и мужчинами
sex_gap <- pivot_wider(subset(indicators, Sex != "Оба пола"),
                       id_cols = c(Year, Reg), names_from = Sex, values_from = e0)
sex_gap$difference <- sex_gap[["Женщины"]] - sex_gap[["Мужчины"]]
p <- ggplot(sex_gap, aes(Year, difference, color = Reg, linetype = Reg)) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = 0, color = "grey55", linewidth = 0.4) +
  scale_color_manual(values = colors) +
  labs(title = "Разница в продолжительности жизни женщин и мужчин",
       subtitle = "2003–2022 гг.", caption = "ОПЖ при рождении: женщины − мужчины.",
       x = NULL, y = "Лет", color = NULL, linetype = NULL)
save_plot(p, "Разница_ОПЖ_женщин_и_мужчин")

# TASK 2. Причины смерти
# 1. Динамика по причинам
for (i in seq_along(causes)) {
  d <- subset(mortality, cause_group == causes[i])
  p <- ggplot(d, aes(Year, SDR, color = Reg, linetype = Reg)) +
    geom_line(linewidth = 1) +
    facet_wrap(~ Sex) +
    scale_color_manual(values = colors) +
    expand_limits(y = 0) +
    labs(title = cause_titles[i], subtitle = "2003–2022 гг.",
         caption = "Стандартизованные коэффициенты. Европейский стандарт 1976 г.",
         x = NULL, y = "На 100 тыс. человек", color = NULL, linetype = NULL)
  save_plot(p, gsub(" ", "_", cause_titles[i]))
}

# 2. Разрыв с Россией
gap <- pivot_wider(mortality, id_cols = c(Year, Sex, cause_group),
                  names_from = Reg, values_from = SDR)
gap$difference <- gap[["Тверская область"]] - gap[["Россия"]]
gap$percent <- (gap[["Тверская область"]] / gap[["Россия"]] - 1) * 100
gap$percent[gap[["Россия"]] == 0] <- NA

p <- ggplot(gap, aes(Year, difference, color = Sex, linetype = Sex)) +
  geom_hline(yintercept = 0, color = "grey55", linewidth = 0.4) +
  geom_line(linewidth = 0.9) +
  facet_wrap(~ cause_group, scales = "free_y", ncol = 2) +
  scale_color_manual(values = c("Мужчины" = "#28678A", "Женщины" = "#8A477E")) +
  labs(title = "Различия в смертности Тверской области и России",
       subtitle = "2003–2022 гг.",
       caption = "Тверская область − Россия. Европейский стандарт 1976 г.",
       x = NULL, y = "Разность коэффициентов на 100 тыс. человек", color = NULL, linetype = NULL)
save_plot(p, "Разница_смертности_Тверь_Россия", height = 11)

# То же сравнение в процентах к российскому коэффициенту
p <- p + aes(y = percent) +
  labs(title = "Отклонение смертности в Тверской области от уровня России",
       y = "Отклонение, %", caption = "Россия = 0%. Европейский стандарт 1976 г.")
save_plot(p, "Отклонение_смертности_от_уровня_России_проценты", height = 11)

# 3. Пандемийные годы ----
d <- subset(mortality, Year >= 2019 & Year <= 2022)
p <- ggplot(d, aes(Year, SDR, color = Reg, linetype = Reg)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 1.5) +
  facet_grid(cause_group ~ Sex, scales = "free_y") +
  scale_color_manual(values = colors) +
  scale_x_continuous(breaks = 2019:2022) +
  expand_limits(y = 0) +
  labs(title = "Смертность по причинам в 2019–2022 гг.",
       caption = "Стандартизованные коэффициенты. Европейский стандарт 1976 г.",
       x = NULL, y = "На 100 тыс. человек", color = NULL, linetype = NULL)
save_plot(p, "Смертность_по_причинам_2019–2022", height = 15)

# 4. Предотвратимая смертность
p <- ggplot(preventable, aes(Year, PMR, color = Reg, linetype = Reg)) +
  geom_line(linewidth = 1) +
  facet_wrap(~ Sex) +
  scale_color_manual(values = colors) +
  expand_limits(y = 0) +
  labs(title = "Предотвратимая смертность до 75 лет",
       subtitle = "2003–2021 гг.",
       caption = "По выбранному перечню причин. Европейский стандарт 1976 г.",
       x = NULL, y = "На 100 тыс. человек", color = NULL, linetype = NULL)
save_plot(p, "Предотвратимая_смертность_до_75_лет")

# 5. Потерянные годы жизни
# Общая шкала для всех выбранных лет и обоих полов
max_loss <- max(lost_years$SYLL[lost_years$Year %in% compare_years]) * 1.05
for (year in compare_years) {
  d <- subset(lost_years, Year == year)
  p <- ggplot(d, aes(SYLL, cause_group, fill = Reg)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.7) +
    facet_wrap(~ Sex) +
    scale_fill_manual(values = colors) +
    scale_y_discrete(limits = rev(causes)) +
    scale_x_continuous(limits = c(0, max_loss)) +
    labs(title = "Потерянные годы жизни по причинам смерти",
         subtitle = paste(year, "г."),
         caption = "Европейский стандарт 1976 г.; норматив оставшейся жизни ВОЗ, 2024 г.",
         x = "Потерянные годы на 1000 человек", y = NULL, fill = NULL)
  save_plot(p, paste0("Потерянные_годы_", year), height = 6)
}

# 6. Доли неточно обозначенных причин по возрастам
age_codes <- c("Drac0", "Drac1", paste0("Drac", seq(5, 85, 5)))
age_labels <- c("0", "1–4", paste0(seq(5, 80, 5), "–", seq(9, 84, 5)), "85+")
ill_long <- pivot_longer(ill_defined, starts_with("Drac"),
                         names_to = "age", values_to = "share")
ill_long$age <- factor(ill_long$age, age_codes, age_labels)
max_share <- max(ill_long$share[ill_long$Year %in% compare_years], na.rm = TRUE) * 1.05

# наконец, графики возрастного распределения долей неточно обозначенных причин смерти для выбранных лет.
for (year in compare_years) {
  d <- subset(ill_long, Year == year)
  p <- ggplot(d, aes(age, share, color = Reg, linetype = Reg, group = Reg)) +
    geom_line(linewidth = 0.9) +
    geom_point(size = 1.5) +
    facet_wrap(~ Sex) +
    scale_color_manual(values = colors) +
    scale_y_continuous(limits = c(0, max_share)) +
    labs(title = "Доля неточно обозначенных причин смерти",
         subtitle = paste(year, "г."), caption = "Класс R МКБ-10.",
         x = "Возраст, лет", y = "Доля смертей, %",
         color = NULL, linetype = NULL) +
    theme(axis.text.x = element_text(angle = 60, hjust = 1))
  save_plot(p, paste0("Неточно_обозначенные_причины_", year), height = 6)
}

message("Готово. Рисунки в PNG и PDF: ", normalizePath(figure_dir))
