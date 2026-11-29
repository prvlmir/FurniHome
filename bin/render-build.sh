#!/usr/bin/env bash

set -e

bundle install

bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:migrate