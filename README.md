# EventHive — Database Design & SQL Queries

## Project Overview

EventHive হলো একটি Event Ticket Booking Database Project। এখানে Users, Events এবং Bookings-এর তথ্য রাখা হয়। এই Database দিয়ে Booking History, Booking না হওয়া Event এবং Ticket Sales ও Revenue বের করা যায়।

## Design Considerations

- Database-এ তিনটি Table রয়েছে: `users`, `events` এবং `bookings`।
- User-এর Role হবে `attendee` অথবা `organizer`; Default হলো `attendee`।
- একজন Organizer অনেক Event তৈরি করতে পারবেন। প্রতিটি Event-এর একজন Organizer থাকবে।
- একজন User একই Event একাধিকবার Book করতে পারবেন।
- Event-এর Title Unique নয়; একই Title-এর একাধিক Event থাকতে পারে।
- Event-এর Capacity Positive হবে এবং Available Seats হবে ০ থেকে Capacity-এর মধ্যে। নতুন Event-এ সব Seat Available থাকবে।
- Ticket Price শূন্য হতে পারবে, কিন্তু Negative হবে না। Monetary Amount দুই Decimal Place-এ রাখা হবে।
- Booking-এর সময়কার Ticket Price অনুযায়ী `total_price` সংরক্ষণ হবে। পরে Event-এর Price পরিবর্তন হলেও পুরোনো Booking Total পরিবর্তন হবে না।
- Booking-এর Status হবে `confirmed` অথবা `cancelled`; Default হলো `confirmed`।
- Confirmed Booking-এ Seat কমবে; Booking Cancel হলে Seat ফেরত আসবে। Cancelled Booking History-তে থাকবে, কিন্তু Sales ও Revenue-তে গণনা হবে না।
- Organizer নিজের Event-এ Booking করতে পারবেন না।
- প্রতিটি Table-এ `created_at` ও `updated_at` Timestamp আছে। Row পরিবর্তন হলে `updated_at` Update হয়।
- Password Plain Text-এ নয়, Hash হিসেবে সংরক্ষণ করা হয়।

## Database Tables

### 1. `users`

User ও Organizer-এর Account Information রাখে।

| Field        | Description                                  |
| ------------ | -------------------------------------------- |
| `id`         | Primary Key, auto-generated                  |
| `name`       | User-এর নাম, required                        |
| `email`      | Required, Unique                             |
| `password`   | Hashed password, required                    |
| `role`       | `attendee` / `organizer`, default `attendee` |
| `created_at` | Auto-generated creation timestamp            |
| `updated_at` | Auto-updated modification timestamp          |

### 2. `events`

সব Event-এর Information রাখে।

| Field             | Description                                             |
| ----------------- | ------------------------------------------------------- |
| `id`              | Primary Key, auto-generated                             |
| `title`           | Event-এর নাম; Unique নয়                                 |
| `description`     | Event-এর বিবরণ                                          |
| `category`        | Event-এর Category                                       |
| `date`            | Event-এর Date ও Time                                    |
| `location`        | Event-এর স্থান                                          |
| `total_seats`     | মোট Seat; ০-এর বেশি                                     |
| `available_seats` | Available Seat; ০ থেকে `total_seats`                    |
| `price`           | প্রতি Ticket-এর Price; ০ বা তার বেশি, দুই Decimal Place |
| `organizer_id`    | Foreign Key → `users.id`                                |
| `created_at`      | Auto-generated creation timestamp                       |
| `updated_at`      | Auto-updated modification timestamp                     |

### 3. `bookings`

প্রতিটি Ticket Booking-এর তথ্য রাখে।

| Field            | Description                                    |
| ---------------- | ---------------------------------------------- |
| `id`             | Primary Key, auto-generated                    |
| `event_id`       | Foreign Key → `events.id`                      |
| `attendee_id`    | Foreign Key → `users.id`                       |
| `tickets_booked` | Book করা Ticket সংখ্যা; কমপক্ষে ১              |
| `total_price`    | Booking-এর সময়ের মোট Price                     |
| `status`         | `confirmed` / `cancelled`, default `confirmed` |
| `created_at`     | Auto-generated creation timestamp              |
| `updated_at`     | Auto-updated modification timestamp            |

## Table Relationships

| Relationship          | Cardinality | অর্থ                                                                                                                 |
| --------------------- | ----------- | -------------------------------------------------------------------------------------------------------------------- |
| `users` → `events`    | 1:N         | একজন Organizer অনেক Event পরিচালনা করতে পারেন; প্রতিটি Event-এর একজন Organizer থাকে।                                 |
| `users` → `bookings`  | 1:N         | একজন User অনেক Booking করতে পারেন; প্রতিটি Booking একজন User-এর।                                                     |
| `events` → `bookings` | 1:N         | একটি Event অনেক Booking পেতে পারে; প্রতিটি Booking একটি Event-এর।                                                    |
| `users` ↔ `events`    | M:N         | `bookings` Table-এর মাধ্যমে একজন User অনেক Event-এ Booking করতে পারেন এবং একটি Event-এ অনেক User Booking করতে পারেন। |

## ERD

ERD Link: [https://drawsql.app/teams/rezowan-mia/diagrams/eventhive](https://drawsql.app/teams/rezowan-mia/diagrams/eventhive)

ERD-তে তিনটি Table, Field, Data Type, PK, FK, Constraints এবং Relationship দেখানো হয়েছে।

## `queries.sql` Explanation

চারটি PostgreSQL Query `queries.sql` ফাইলে Assignment-এর নির্ধারিত ক্রমে রাখা হয়েছে।

### Query 1 — Booking History (`INNER JOIN`)

সব Booking দেখায়—Cancelled Booking-সহ। User ও Event-এর তথ্য যুক্ত করে এবং Booking ID অনুযায়ী ছোট থেকে বড় ক্রমে সাজায়।

### Query 2 — Events with No Booking History (`NOT EXISTS`)

যেসব Event-এ কখনো কোনো Booking হয়নি, সেগুলো দেখায়। শুধু Cancelled Booking থাকলেও সেটি Booking History হিসেবে গণ্য হয়।

### Query 3 — Available Tech Events (`WHERE`, `AND`, `ORDER BY`)

`tech` Category-এর যেসব Event-এ Seat Available আছে এবং Event Date `2027-02-01 09:00:00+06` বা তার পরে, সেগুলো দেখায়। Event Date ও Event ID অনুযায়ী সাজায়।

### Query 4 — Ticket Sales and Revenue (`WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`)

শুধু Confirmed Booking গণনা করে। দুইটির বেশি Confirmed Booking থাকা Event-এর Booking সংখ্যা, Ticket বিক্রি এবং Revenue দেখায়। একই Title-এর Event আলাদা রাখে; Revenue বেশি থেকে কম ক্রমে সাজায়।

## Key Features

- তিনটি সম্পর্কযুক্ত Table এবং PK/FK Constraints
- User Role, Booking Status ও Seat-এর Validity Check
- Booking ও Cancellation অনুযায়ী Seat Management
- Booking-এর সময়কার Price সংরক্ষণ
- Cancelled Booking History-তে রাখা, কিন্তু Revenue থেকে বাদ দেওয়া
- `INNER JOIN`, `NOT EXISTS`, Filtering এবং Grouping-এর ব্যবহার
- `created_at` ও `updated_at` Timestamp Management

## Viva Video

**Viva Video Link:** [https://drive.google.com/drive/folders/1OL8WYXatw7PB2gJWYZ1Xba_qGGxUSdrb](https://drive.google.com/drive/folders/1OL8WYXatw7PB2gJWYZ1Xba_qGGxUSdrb)

চারটি Viva প্রশ্নের উত্তর ভিডিওতে দেওয়া হবে। প্রতিটি উত্তর ২–৪ মিনিটের হবে এবং পুরো সময় Face Camera-তে দৃশ্যমান থাকবে।

## Conclusion

EventHive একটি PostgreSQL Database Project, যেখানে Users, Events ও Bookings-এর সম্পর্ক তৈরি করা হয়েছে। এর মাধ্যমে Database Design, Constraints, Relationships এবং প্রয়োজনীয় SQL Reporting Query অনুশীলন করা হয়েছে।
