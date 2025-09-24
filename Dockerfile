FROM ruby:3.1-alpine

WORKDIR /app

# Установка зависимостей системы
RUN apk add --no-cache build-base

# Копирование Gemfile
COPY Gemfile Gemfile.lock ./

# Установка gem'ов
RUN bundle install

# Копирование кода приложения
COPY . .

# Создание папки для хранения
RUN mkdir -p storage

ENTRYPOINT ["ruby", "wallet.rb"]
