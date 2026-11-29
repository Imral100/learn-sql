-- =====================================================================
-- employee-manager: görev verisi
-- 10 departman (Legal ve Research boş), 234 çalışan, 6 seviyeli hiyerarşi:
--   CEO → departman başkanı → müdür → takım lideri → çalışan → stajyer
--   (bazı müdürlerin takım lideri yok, çalışanlar doğrudan müdüre bağlı)
--
-- Bilerek eklenen durumlar:
--   - yöneticisi olmayan İKİ kişi: CEO ve danışman (departmanı da yok)
--   - departmansız çalışanlar
--   - başka departmandaki bir yöneticiye bağlı çalışanlar
--   - yöneticisinden fazla kazananlar, yöneticisinden önce işe girenler
--   - departmanda en yüksek maaşta eşitlik, aynı maaşı alan çalışanlar
--   - AYNI İSİMLİ farklı kişiler (Aysel Mammadova, Murad Karimov)
--   - kuruşlu maaşlar, aynı gün işe girenler, 2026'da işe girenler
--
-- schema.sql'den SONRA çalıştır. Satırların sırası önemli: her yönetici,
-- bağlı çalışanlarından önce eklenir (FK). id'ler 1'den başlamalı
-- (schema.sql tabloları yeniden kurduğu için öyle olur).
-- =====================================================================
set search_path to employee_manager;

insert into department (name) values
  ('Management'),
  ('Engineering'),
  ('Sales'),
  ('HR'),
  ('Finance'),
  ('Marketing'),
  ('Support'),
  ('Operations'),
  ('Legal'),
  ('Research');

insert into employee (name, department_id, manager_id, salary, hire_date) values
  ('Rashad Aliyev', 1, null, 15000, '2010-02-01'),   -- 1
  ('Aysel Mammadova', 1, 1, 4200, '2014-05-12'),   -- 2
  ('Teymur Suleymanov', 1, 1, 3900, '2021-09-06'),   -- 3
  ('Leyla Hasanova', 2, 1, 11000, '2011-03-14'),   -- 4
  ('Kamran Huseynov', 3, 1, 9500, '2011-09-01'),   -- 5
  ('Nigar Guliyeva', 4, 1, 7000, '2013-01-21'),   -- 6
  ('Fuad Ismayilov', 5, 1, 9500, '2012-06-04'),   -- 7
  ('Sabina Abbasova', 6, 1, 8000, '2014-02-17'),   -- 8
  ('Elvin Rzayev', 7, 1, 7500, '2015-04-01'),   -- 9
  ('Tural Jafarov', 8, 1, 8500, '2013-10-07'),   -- 10
  ('Fidan Akhundova', 2, 4, 7700, '2018-12-03'),   -- 11
  ('Rena Salimova', 2, 11, 7150, '2021-10-03'),   -- 12
  ('Aida Aliyeva', 2, 12, 4750, '2018-06-23'),   -- 13
  ('Orxan Hajiyev', 2, 12, 2800.25, '2025-08-31'),   -- 14
  ('Matanat Babayeva', 2, 12, 7400, '2023-05-05'),   -- 15
  ('Azer Salimov', 2, 12, 4000, '2026-10-31'),   -- 16
  ('Gunel Safarova', 2, 12, 3850, '2022-01-20'),   -- 17
  ('Ilaha Hajiyeva', 2, 12, 3250, '2026-01-17'),   -- 18
  ('Kamala Karimova', 2, 11, 5650, '2022-03-24'),   -- 19
  ('Ceyhun Mustafayev', 2, 19, 3050, '2023-09-05'),   -- 20
  ('Gulnara Sadigova', 2, 19, 3150, '2024-09-02'),   -- 21
  ('Sevil Akhundova', 2, 19, 4350, '2023-09-04'),   -- 22
  ('Rena Askerova', 2, 19, 4300, '2024-03-17'),   -- 23
  ('Kamala Rzayeva', 2, 19, 5250, '2022-08-16'),   -- 24
  ('Orkhan Suleymanov', 2, 19, 4900, '2020-05-27'),   -- 25
  ('Afag Guliyeva', 2, 19, 4300, '2026-03-01'),   -- 26
  ('Lala Musayeva', 2, 11, 7050, '2014-12-05'),   -- 27
  ('Vusala Jafarova', 2, 27, 4550, '2023-02-12'),   -- 28
  ('Aytan Salimova', 2, 27, 4850, '2023-08-31'),   -- 29
  ('Elchin Mustafayev', 2, 27, 3400, '2022-07-27'),   -- 30
  ('Fuad Guliyev', 2, 27, 4850, '2026-01-10'),   -- 31
  ('Nurlana Mehdiyeva', 2, 27, 4350.75, '2022-11-24'),   -- 32
  ('Ali Ibrahimov', 2, 4, 8450, '2015-05-06'),   -- 33
  ('Khadija Gasimova', 2, 33, 5700, '2021-05-19'),   -- 34
  ('Sona Jafarova', 2, 34, 4200, '2026-04-18'),   -- 35
  ('Namig Orujov', 2, 34, 5100, '2023-07-11'),   -- 36
  ('Javid Akhundov', 2, 34, 4350, '2022-12-08'),   -- 37
  ('Zaur Guliyev', 2, 34, 4200, '2026-04-04'),   -- 38
  ('Vugar Askerov', 2, 34, 4500, '2026-05-13'),   -- 39
  ('Ruslan Rzayev', 2, 34, 3150, '2024-05-09'),   -- 40
  ('Lamiya Qurbanova', 2, 33, 6700, '2016-02-04'),   -- 41
  ('Habib Askerov', 2, 41, 5250.99, '2025-10-27'),   -- 42
  ('Inara Safarova', 2, 41, 3200, '2021-01-09'),   -- 43
  ('Anar Valiyev', 2, 41, 5000, '2020-07-22'),   -- 44
  ('Mahir Ismayilov', 2, 41, 3200, '2023-12-08'),   -- 45
  ('Gulnar Suleymanova', 2, 41, 4100, '2019-04-25'),   -- 46
  ('Ruslan Rahimov', 2, 33, 5600, '2022-08-05'),   -- 47
  ('Tural Mammadov', 2, 47, 3900, '2025-01-12'),   -- 48
  ('Nigar Aliyeva', 2, 47, 6900, '2024-04-04'),   -- 49
  ('Parvana Babayeva', 2, 47, 3150.99, '2024-05-09'),   -- 50
  ('Ayaz Salimov', 2, 47, 3300, '2023-01-15'),   -- 51
  ('Khadija Valiyeva', 2, 4, 8050, '2014-11-26'),   -- 52
  ('Orkhan Hasanov', 2, 52, 6850, '2015-01-31'),   -- 53
  ('Turkan Mammadova', 2, 53, 4850, '2020-06-18'),   -- 54
  ('Parvana Sadigova', 2, 53, 5200, '2021-09-16'),   -- 55
  ('Yusif Akhundov', 2, 53, 2850, '2015-12-24'),   -- 56
  ('Nurlana Akhundova', 2, 53, 3200, '2016-03-30'),   -- 57
  ('Samira Jafarova', 2, 53, 4150, '2020-04-24'),   -- 58
  ('Samira Karimova', 2, 52, 6150, '2016-12-26'),   -- 59
  ('Seymur Nasirov', 2, 59, 5400.25, '2020-03-09'),   -- 60
  ('Tahir Suleymanov', 2, 59, 4300, '2020-06-21'),   -- 61
  ('Nurlana Salimova', 2, 59, 3650, '2014-04-17'),   -- 62
  ('Shahla Aliyeva', 2, 59, 3050, '2025-04-27'),   -- 63
  ('Rena Gasimova', 2, 59, 5300, '2024-10-10'),   -- 64
  ('Turkan Aliyeva', 2, 59, 3900, '2024-12-06'),   -- 65
  ('Yusif Askerov', 2, 4, 8700, '2013-02-03'),   -- 66
  ('Lamiya Gasimova', 2, 66, 5400, '2020-02-25'),   -- 67
  ('Elnur Askerov', 2, 66, 3850, '2021-08-18'),   -- 68
  ('Farid Huseynov', 2, 66, 4350, '2015-04-18'),   -- 69
  ('Arzu Safarova', 2, 66, 5550, '2015-06-09'),   -- 70
  ('Sona Babayeva', 2, 66, 3850, '2020-06-08'),   -- 71
  ('Tahir Ismayilov', 2, 66, 3800, '2016-03-08'),   -- 72
  ('Farid Mustafayev', 2, 66, 3000, '2014-04-24'),   -- 73
  ('Ramil Huseynov', 2, 66, 3300, '2021-11-10'),   -- 74
  ('Arzu Babayeva', 3, 5, 8100, '2011-05-29'),   -- 75
  ('Fatima Mammadova', 3, 75, 6750, '2018-05-03'),   -- 76
  ('Sevil Hajiyeva', 3, 76, 4000, '2024-09-02'),   -- 77
  ('Matanat Najafova', 3, 76, 4250, '2023-07-12'),   -- 78
  ('Arzu Mammadova', 3, 76, 5000, '2023-11-11'),   -- 79
  ('Ilaha Bayramova', 3, 76, 3700, '2020-02-05'),   -- 80
  ('Lala Karimova', 3, 76, 5100, '2021-02-10'),   -- 81
  ('Nigar Gasimova', 3, 76, 3700, '2019-06-10'),   -- 82
  ('Ilkin Ismayilov', 3, 76, 4600.25, '2018-12-19'),   -- 83
  ('Rufat Najafov', 3, 75, 9300, '2020-02-04'),   -- 84
  ('Nigar Mustafayeva', 3, 84, 4500, '2020-08-17'),   -- 85
  ('Rovshan Rzayev', 3, 84, 5100, '2019-05-26'),   -- 86
  ('Anar Ismayilov', 3, 84, 4350, '2020-03-28'),   -- 87
  ('Vusala Qurbanova', 3, 84, 4400, '2022-03-06'),   -- 88
  ('Samir Rzayev', 3, 84, 2700, '2020-03-16'),   -- 89
  ('Rena Jafarova', 3, 84, 3650, '2020-09-07'),   -- 90
  ('Sevda Orujova', 3, 75, 5550, '2019-05-19'),   -- 91
  ('Sona Orujova', 3, 91, 3450, '2021-04-12'),   -- 92
  ('Sevinj Mammadova', 3, 91, 4750, '2025-05-06'),   -- 93
  ('Aida Ibrahimova', 3, 91, 2800, '2026-07-20'),   -- 94
  ('Konul Mehdiyeva', 3, 91, 5000, '2025-12-11'),   -- 95
  ('Ilgar Salimov', 3, 91, 3350, '2022-12-10'),   -- 96
  ('Ruslan Najafov', 3, 5, 7750, '2014-11-28'),   -- 97
  ('Emin Akhundov', 3, 97, 6550, '2019-10-12'),   -- 98
  ('Vusal Musayev', 3, 98, 3950, '2020-06-21'),   -- 99
  ('Arzu Orujova', 3, 98, 4300, '2024-04-06'),   -- 100
  ('Banu Ismayilova', 3, 98, 2900, '2021-04-24'),   -- 101
  ('Nargiz Guliyeva', 3, 98, 4900, '2024-07-27'),   -- 102
  ('Ali Askerov', 3, 98, 3600, '2023-03-28'),   -- 103
  ('Samira Gasimova', 3, 98, 4300, '2017-04-30'),   -- 104
  ('Sona Huseynova', 3, 97, 5400, '2015-08-16'),   -- 105
  ('Kamal Jafarov', 3, 105, 3600, '2015-11-19'),   -- 106
  ('Zeynep Ismayilova', 3, 105, 3550, '2017-12-25'),   -- 107
  ('Anar Rahimov', 3, 105, 3250, '2026-06-28'),   -- 108
  ('Sevil Musayeva', 3, 105, 4150, '2025-12-17'),   -- 109
  ('Nihad Ismayilov', 3, 105, 4950, '2020-05-31'),   -- 110
  ('Nihad Guliyev', 3, 5, 7150, '2012-01-29'),   -- 111
  ('Mahir Akhundov', 3, 111, 5100, '2021-03-26'),   -- 112
  ('Ilgar Hasanov', 3, 111, 4000, '2016-09-18'),   -- 113
  ('Sevil Valiyeva', 3, 111, 3600.25, '2014-11-15'),   -- 114
  ('Gulnara Huseynova', 3, 111, 5500, '2022-06-22'),   -- 115
  ('Ayaz Karimov', 3, 111, 4900, '2014-10-17'),   -- 116
  ('Seymur Huseynov', 3, 111, 4600, '2019-06-21'),   -- 117
  ('Matanat Orujova', 3, 111, 4300, '2025-06-23'),   -- 118
  ('Tural Nasirov', 4, 6, 5850, '2018-05-04'),   -- 119
  ('Nargiz Nasirova', 4, 119, 3800, '2019-08-21'),   -- 120
  ('Teymur Gasimov', 4, 119, 3800, '2020-05-09'),   -- 121
  ('Ofelya Sadigova', 4, 119, 6200, '2021-01-01'),   -- 122
  ('Ceyhun Rzayev', 4, 119, 4600, '2025-12-19'),   -- 123
  ('Arzu Mustafayeva', 4, 119, 4250, '2020-10-28'),   -- 124
  ('Elshad Askerov', 4, 119, 4500, '2024-01-26'),   -- 125
  ('Rauf Orujov', 4, 6, 5950, '2014-09-12'),   -- 126
  ('Parvana Jafarova', 4, 126, 2850, '2020-04-03'),   -- 127
  ('Rauf Guliyev', 4, 126, 4150, '2023-05-25'),   -- 128
  ('Sanan Hajiyev', 4, 126, 4400, '2018-06-16'),   -- 129
  ('Orkhan Babayev', 5, 7, 7950, '2014-04-29'),   -- 130
  ('Gulnara Mehdiyeva', 5, 130, 6350, '2021-05-02'),   -- 131
  ('Ofelya Nasirova', 5, 131, 4350.99, '2023-09-17'),   -- 132
  ('Huseyn Babayev', 5, 131, 2800.50, '2026-04-18'),   -- 133
  ('Leyla Jafarova', 5, 131, 4400, '2024-10-31'),   -- 134
  ('Habib Musayev', 5, 131, 4600, '2023-02-21'),   -- 135
  ('Afag Sadigova', 5, 131, 4150, '2022-09-28'),   -- 136
  ('Kenan Musayev', 5, 130, 5450, '2019-06-02'),   -- 137
  ('Sevinj Aliyeva', 5, 137, 5100, '2020-06-16'),   -- 138
  ('Javid Valiyev', 5, 137, 4650, '2021-07-05'),   -- 139
  ('Zeynep Gasimova', 5, 137, 5100, '2019-07-09'),   -- 140
  ('Rauf Rzayev', 5, 137, 4100, '2020-06-10'),   -- 141
  ('Tunzala Karimova', 5, 7, 6900, '2016-02-04'),   -- 142
  ('Matanat Askerova', 5, 142, 4600, '2016-12-13'),   -- 143
  ('Zaur Mammadov', 5, 142, 3400, '2021-01-28'),   -- 144
  ('Shahla Mehdiyeva', 5, 142, 4350, '2022-05-11'),   -- 145
  ('Azer Babayev', 5, 142, 4750, '2020-04-11'),   -- 146
  ('Tahir Orujov', 5, 142, 3650, '2016-04-27'),   -- 147
  ('Kamran Ibrahimov', 6, 8, 7100, '2015-03-09'),   -- 148
  ('Zeynep Najafova', 6, 148, 5150, '2018-07-04'),   -- 149
  ('Gulnar Abbasova', 6, 149, 4200, '2018-10-10'),   -- 150
  ('Tural Safarov', 6, 149, 4400, '2023-05-27'),   -- 151
  ('Gulnar Ibrahimova', 6, 149, 4300.25, '2018-12-14'),   -- 152
  ('Nurlana Valiyeva', 6, 149, 3350, '2021-11-04'),   -- 153
  ('Gunay Ismayilova', 6, 149, 2550, '2026-09-18'),   -- 154
  ('Turkan Nasirova', 6, 149, 3150, '2026-06-13'),   -- 155
  ('Nurlana Suleymanova', 6, 8, 7150, '2017-05-22'),   -- 156
  ('Ulviyya Aliyeva', 6, 156, 4000, '2018-12-10'),   -- 157
  ('Rufat Guliyev', 6, 156, 4150, '2018-09-17'),   -- 158
  ('Tunzala Ibrahimova', 6, 156, 2950, '2021-11-12'),   -- 159
  ('Sevinj Najafova', 6, 156, 4600, '2020-03-29'),   -- 160
  ('Vusala Abbasova', 6, 156, 3000, '2022-05-12'),   -- 161
  ('Konul Safarova', 7, 9, 7500, '2015-08-30'),   -- 162
  ('Ofelya Askerova', 7, 162, 4250, '2021-03-09'),   -- 163
  ('Lamiya Salimova', 7, 163, 3050, '2026-05-30'),   -- 164
  ('Javid Gasimov', 7, 163, 3200, '2021-08-26'),   -- 165
  ('Ali Mammadov', 7, 163, 2650, '2024-08-21'),   -- 166
  ('Ayaz Ibrahimov', 7, 163, 3800, '2026-07-12'),   -- 167
  ('Teymur Najafov', 7, 163, 3800, '2021-07-08'),   -- 168
  ('Rena Guliyeva', 7, 163, 3100, '2021-09-21'),   -- 169
  ('Afag Aliyeva', 7, 163, 2250, '2021-07-11'),   -- 170
  ('Tunzala Bayramova', 7, 163, 2900, '2022-07-30'),   -- 171
  ('Teymur Abbasov', 7, 162, 4300, '2018-02-10'),   -- 172
  ('Vusal Rzayev', 7, 172, 2800, '2023-03-30'),   -- 173
  ('Ilgar Ismayilov', 7, 172, 3800, '2026-09-28'),   -- 174
  ('Namig Hajiyev', 7, 172, 3250, '2023-09-05'),   -- 175
  ('Banu Safarova', 7, 172, 3500, '2026-02-10'),   -- 176
  ('Afag Hasanova', 7, 172, 2750, '2024-01-10'),   -- 177
  ('Murad Najafov', 7, 172, 4050, '2023-07-04'),   -- 178
  ('Emil Musayev', 7, 172, 3450, '2019-03-09'),   -- 179
  ('Khadija Aliyeva', 7, 9, 6100, '2019-10-27'),   -- 180
  ('Banu Salimova', 7, 180, 4600, '2020-07-06'),   -- 181
  ('Rashad Ibrahimov', 7, 181, 3750, '2022-11-13'),   -- 182
  ('Azer Ibrahimov', 7, 181, 2500, '2020-12-08'),   -- 183
  ('Kenan Najafov', 7, 181, 3550, '2022-05-09'),   -- 184
  ('Aysel Mehdiyeva', 7, 181, 3850, '2024-09-02'),   -- 185
  ('Yusif Hasanov', 7, 181, 3550, '2022-12-03'),   -- 186
  ('Nurlana Orujova', 7, 181, 3750, '2026-05-27'),   -- 187
  ('Ilaha Mammadova', 7, 180, 4300, '2021-06-17'),   -- 188
  ('Huseyn Salimov', 7, 188, 3900, '2026-07-22'),   -- 189
  ('Vusala Aliyeva', 7, 188, 2550, '2026-02-22'),   -- 190
  ('Orxan Rahimov', 7, 188, 2350, '2022-01-23'),   -- 191
  ('Nigar Mammadova', 7, 188, 2300, '2025-03-13'),   -- 192
  ('Mehriban Bayramova', 7, 188, 2550, '2022-09-06'),   -- 193
  ('Tahir Bayramov', 7, 188, 3550, '2024-10-23'),   -- 194
  ('Teymur Sadigov', 8, 10, 6950, '2015-10-31'),   -- 195
  ('Rasim Ismayilov', 8, 195, 5450, '2016-09-20'),   -- 196
  ('Emin Askerov', 8, 196, 3550, '2020-09-10'),   -- 197
  ('Emil Rahimov', 8, 196, 2450.99, '2021-03-11'),   -- 198
  ('Ilaha Rzayeva', 8, 196, 4000, '2019-01-10'),   -- 199
  ('Leman Aliyeva', 8, 196, 3450, '2021-12-28'),   -- 200
  ('Nurlana Huseynova', 8, 196, 4150, '2019-07-17'),   -- 201
  ('Tural Gasimov', 8, 196, 2850, '2020-06-05'),   -- 202
  ('Fidan Salimova', 8, 10, 9000, '2015-09-21'),   -- 203
  ('Ruslan Mammadov', 8, 203, 3350, '2023-06-01'),   -- 204
  ('Javid Mehdiyev', 8, 203, 3700, '2024-09-02'),   -- 205
  ('Fuad Abbasov', 8, 203, 4800, '2024-08-16'),   -- 206
  ('Aytan Huseynova', 8, 203, 3950, '2020-11-13'),   -- 207
  ('Ali Hajiyev', 8, 203, 4150, '2021-11-09'),   -- 208
  ('Ruslan Musayev', 8, 203, 4600.99, '2026-06-02'),   -- 209
  ('Murad Ismayilov', 8, 203, 4600, '2016-02-14'),   -- 210
  ('Ayaz Musayev', 2, 43, 1500, '2025-09-09'),   -- 211
  ('Ali Safarov', 2, 44, 1900, '2025-03-07'),   -- 212
  ('Leman Gasimova', 2, 44, 1650, '2025-09-26'),   -- 213
  ('Shahla Gasimova', 2, 46, 1800, '2025-09-04'),   -- 214
  ('Zaur Rahimov', 2, 54, 1900, '2025-01-29'),   -- 215
  ('Vusal Gasimov', 2, 55, 1650, '2025-10-03'),   -- 216
  ('Huseyn Musayev', 2, 56, 1600, '2025-09-07'),   -- 217
  ('Kamala Sadigova', 2, 56, 1900, '2026-04-29'),   -- 218
  ('Konul Qurbanova', 2, 57, 2100, '2025-06-03'),   -- 219
  ('Ilkin Guliyev', 2, 57, 1500, '2026-05-28'),   -- 220
  ('Huseyn Bayramov', null, null, 6000, '2019-11-01'),   -- 221
  ('Azer Hasanov', null, 1, 3500, '2024-02-01'),   -- 222
  ('Aida Huseynova', null, 1, 4000, '2025-06-01'),   -- 223
  ('Togrul Karimov', null, 11, 5200, '2023-03-15'),   -- 224
  ('Kamala Qurbanova', null, 221, 3000, '2026-04-01'),   -- 225
  ('Turkan Karimova', 6, 75, 4600, '2023-06-29'),   -- 226
  ('Kamran Babayev', 6, 75, 4300, '2025-10-01'),   -- 227
  ('Ceyhun Askerov', 5, 195, 4800, '2016-06-09'),   -- 228
  ('Aynur Valiyeva', 2, 9, 5100, '2026-02-27'),   -- 229
  ('Afag Huseynova', 7, 4, 4400, '2012-06-11'),   -- 230
  ('Rufat Karimov', 4, 1, 5000, '2020-08-03'),   -- 231
  ('Aysel Mammadova', 2, 12, 4700, '2022-03-01'),   -- 232
  ('Murad Karimov', 3, 76, 3600, '2023-07-10'),   -- 233
  ('Murad Karimov', 7, 188, 2900, '2024-01-15');   -- 234
