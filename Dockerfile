FROM ruby:3.2-alpine

RUN apk add --no-cache build-base yaml-dev

WORKDIR /app

COPY Gemfile* ./

RUN bundle install --without development test

COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "puma", "-p", "3000", "-e", "production"]
