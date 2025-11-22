FROM ruby:3.4.5-slim

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libpq-dev libyaml-dev pkg-config sudo && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

RUN groupadd -g 1000 appuser && \
    useradd -u 1000 -g appuser -m -s /bin/bash appuser && \
    mkdir -p /app && \
    chown -R appuser:appuser /app

WORKDIR /app

RUN gem install bundler

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .
RUN chown -R appuser:appuser /app && \
    chown -R appuser:appuser /usr/local/bundle 2>/dev/null || true

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000

CMD ["bash", "-c", "bundle exec rails s -b 0.0.0.0"]
