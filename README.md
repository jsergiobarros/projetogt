# Projeto GT - Loja Online com Recomendações IA

Uma loja online construída com Ruby on Rails 7, utilizando SQLite para desenvolvimento. Inclui autenticação de usuários, carrinho de compras e integração com IA generativa para recomendações de produtos.

## Funcionalidades

- **Produtos**: Lista de produtos diversos de mercado (100+ itens)
- **Carrinho**: Adicionar produtos ao carrinho (requer login)
- **Recomendações IA**: Serviço que utiliza OpenAI para sugerir produtos relacionados baseados no carrinho
- **Autenticação**: Sistema de login/registro com Devise

## Ruby version

- Ruby 3.2.2
- Rails 7.2.3

## System dependencies

- SQLite3
- OpenAI API (para recomendações)

## Configuration

1. Clone o repositório
2. `bundle install`
3. `rails db:create`
4. `rails db:migrate`
5. `rails db:seed` (para popular produtos)
6. Configure `OPENAI_API_KEY` no arquivo `.env` para recomendações

## Database creation

`rails db:create`

## Database initialization

`rails db:migrate && rails db:seed`

## How to run the test suite

`rails test`

## Services

- OpenAI API para recomendações de produtos

## Deployment instructions

Configure variáveis de ambiente para produção e implante no seu servidor preferido.
