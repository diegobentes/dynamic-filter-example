# Dynamic Filter Example

Aplicação Rails demonstrando uma arquitetura de **filtros dinâmicos reutilizáveis** via concerns do ActiveRecord, integrada com paginação (Pagy) e formulários reativos com Stimulus/Hotwire.

O domínio é um sistema de gestão hoteleira: hotéis, quartos, reservas e hóspedes.

---

## Stack

| Camada | Tecnologia |
|---|---|
| Backend | Ruby 4.0.3 · Rails 8.1 |
| Banco de dados | PostgreSQL 18 |
| Frontend | Hotwire (Turbo + Stimulus) · Importmap |
| Asset pipeline | Propshaft |
| Paginação | Pagy 9.x |
| Jobs / Cache / WS | Solid Queue · Solid Cache · Solid Cable |
| Infraestrutura local | Docker · Dip |

---

## Rodando localmente

### Pré-requisitos

- [Docker](https://www.docker.com/)
- [Dip](https://github.com/bibendi/dip) (`gem install dip`)

### Primeira vez

```bash
dip provision   # build das imagens + bundle install + db:seed
dip server      # inicia em http://localhost:3000
```

### Comandos do dia a dia

```bash
dip server                  # sobe o servidor
dip rails console           # console Rails
dip rails db:migrate        # migrations
dip rails test              # suite de testes completa
dip rails test <arquivo>    # arquivo ou linha específica
dip bash                    # shell dentro do container
dip bundle install          # após alterar o Gemfile
```

---

## Arquitetura de filtros

O núcleo do projeto é o concern `Filterable` (`app/models/concerns/filterable.rb`), incluído em todos os models. Ele expõe o scope `filter_by(params)` que constrói queries ActiveRecord seguras a partir de um hash de parâmetros.

### Tipos de filtro suportados

**Escalar** — string usa `ILIKE`, outros tipos usam igualdade exata:
```ruby
Hotel.filter_by(name: "ibis", stars: 4)
```

**Operadores** — hash com operador explícito:
```ruby
Room.filter_by(price_per_night: { gte: 100, lte: 300 })
Reservation.filter_by(check_in: { gte: "2026-01-01" })
# Operadores: :eq :neq :gt :gte :lt :lte :like :not_null :null
```

**Array** — múltiplos valores (`IN`):
```ruby
Reservation.filter_by(status: ["confirmed", "checked_in"])
```

**Associação** — filtra via join usando o nome da associação como chave:
```ruby
Hotel.filter_by(rooms: { room_type: "suite" })
```

Datas no formato `YYYY-MM-DD` são detectadas e convertidas automaticamente para o tipo da coluna (`date` ou `datetime`). Nomes de colunas são validados contra `column_names` para evitar SQL injection.

Os controllers usam ainda dois outros concerns:

- **`Sortable`** — ordena por `params[:sort]` no formato `"coluna"` ou `"associacao.coluna"`.
- **`Pageable`** — integra o Pagy com suporte a `params[:per_page]` (máx. 100, padrão 25).

---

## Estrutura de rotas

```
GET  /                            → hotels#index
     /hotels/:id/rooms            → rooms (sem show)
     /hotels/:hotel_id/reservations/:id/guests  → guests (sem show)
PATCH /hotels/:hotel_id/reservations/:id/assign_rooms
```

Quartos e hóspedes não têm página `show` — são visualizados no contexto do recurso pai.

---

## Frontend

Os formulários de filtro são controlados pelo **FilterFormController** (Stimulus):

- Inputs de texto: debounce de 400ms antes de submeter
- Selects e datas: submissão imediata
- Botão "limpar": reseta todos os campos e submete
- Ao filtrar, `page` é resetado para 1 automaticamente

O formulário de reserva usa o **ReservationFormController** para calcular em tempo real o número de diárias e o preço total com base nos quartos selecionados (via atributo `data-price` nos checkboxes).

---

## Testes

```bash
dip rails test                                    # todos os testes
dip rails test test/models/hotel_test.rb          # arquivo
dip rails test test/models/hotel_test.rb:42       # linha específica
```

Framework: Minitest com fixtures. Testes de sistema com Capybara + Selenium.
