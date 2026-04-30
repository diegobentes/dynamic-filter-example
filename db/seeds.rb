puts "Limpando dados anteriores..."
GuestRoom.delete_all
ReservationRoom.delete_all
Guest.delete_all
Reservation.delete_all
Room.delete_all
Hotel.delete_all

srand(42)

# ── Data pools ──────────────────────────────────────────────────────────────

HOTEL_DATA = [
  { name: "Grand Hotel São Paulo",   city: "São Paulo",       state: "SP", stars: 5, address: "Av. Paulista, 1000",       phone: "(11) 3300-4000" },
  { name: "Carioca Palace Hotel",    city: "Rio de Janeiro",  state: "RJ", stars: 4, address: "Av. Atlântica, 500",        phone: "(21) 2550-3000" },
  { name: "Pousada do Sol",          city: "Florianópolis",   state: "SC", stars: 3, address: "Rua das Flores, 200",       phone: "(48) 3322-1100" },
  { name: "Hotel Imperial Mineiro",  city: "Belo Horizonte",  state: "MG", stars: 4, address: "Av. do Contorno, 750",      phone: "(31) 3200-5500" },
  { name: "Resort Bahia Mar",        city: "Salvador",        state: "BA", stars: 5, address: "Av. Oceânica, 3800",        phone: "(71) 3370-8800" },
  { name: "Hotel Recife Business",   city: "Recife",          state: "PE", stars: 3, address: "Rua do Bom Jesus, 300",     phone: "(81) 3224-7700" },
  { name: "Pousada Serra Gaúcha",    city: "Gramado",         state: "RS", stars: 4, address: "Rua Bela Vista, 85",        phone: "(54) 3286-2200" },
  { name: "Hotel Cuiabá Central",    city: "Cuiabá",          state: "MT", stars: 3, address: "Av. Getúlio Vargas, 1200",  phone: "(65) 3314-0900" },
].freeze

FIRST_NAMES = %w[
  Ana Bruno Carlos Daniela Eduardo Fernanda Gabriel Helena Igor Juliana
  Karen Lucas Marina Nelson Olivia Paulo Raquel Sérgio Tatiana Ulisses
  Vanessa Wilson Ximena Yasmin Zé Aline Beatriz Caio Diego Elisa
  Felipe Giovana Henrique Isabela João Karina Leandro Mariana Natan Otávio
].freeze

LAST_NAMES = %w[
  Silva Santos Oliveira Souza Lima Pereira Costa Rodrigues Almeida Nascimento
  Ferreira Araújo Melo Cavalcante Barbosa Carvalho Ribeiro Fernandes Gomes Martins
  Teixeira Monteiro Freitas Borges Cardoso Correia Miranda Dias Castro Cunha
].freeze

EMAILS_DOMAIN = %w[gmail.com hotmail.com yahoo.com.br outlook.com uol.com.br icloud.com].freeze

ROOM_DESCRIPTIONS = [
  "Vista para o jardim, ar condicionado, TV a cabo",
  "Vista para a cidade, minibar, cofre",
  "Varanda privativa, banheira de hidromassagem",
  "Quarto amplo, mesa de trabalho, frigobar",
  "Vista para o mar, decoração temática",
  "Quarto luminoso, piso de madeira, Wi-Fi de alta velocidade",
  "Cama king size, blackout completo, chuveiro duplo",
  "Duplex, sala de estar integrada, vista panorâmica",
  nil, nil
].freeze

# ── Helpers ──────────────────────────────────────────────────────────────────

def random_name
  "#{FIRST_NAMES.sample} #{LAST_NAMES.sample}"
end

def random_email(name)
  base = name.downcase
         .gsub(/\s+/, ".")
         .tr("áàãâä", "a").tr("éèêë", "e").tr("íìîï", "i")
         .tr("óòõôö", "o").tr("úùûü", "u").tr("ç", "c")
         .tr("ñ", "n")
  "#{base}#{rand(100) > 50 ? rand(99) : ""}@#{EMAILS_DOMAIN.sample}"
end

def random_document(type)
  case type
  when "cpf"
    "#{rand(100..999)}.#{rand(100..999)}.#{rand(100..999)}-#{rand(10..99)}"
  when "rg"
    "#{rand(10..99)}.#{rand(100..999)}.#{rand(100..999)}-#{rand(1..9)}"
  when "passport"
    "#{("A".."Z").to_a.sample(2).join}#{rand(100_000..999_999)}"
  end
end

def room_number_for(index, floor: nil)
  f = floor || (index / 10 + 1)
  n = (index % 10) + 1
  "#{f}#{n.to_s.rjust(2, '0')}"
end

# ── Hotels & Rooms ───────────────────────────────────────────────────────────

puts "Criando hotéis e quartos..."

hotels = HOTEL_DATA.map do |data|
  hotel = Hotel.create!(data)

  room_count = rand(18..28)
  room_count.times.with_index(1) do |_, idx|
    floor = (idx - 1) / 8 + 1
    number = "#{floor}#{((idx - 1) % 8 + 1).to_s.rjust(2, '0')}"

    type_roll = rand(100)
    room_type = case type_roll
                when  0..19 then "single"
                when 20..59 then "double"
                when 60..79 then "triple"
                else             "suite"
                end

    capacity = { "single" => 1, "double" => 2, "triple" => 3, "suite" => rand(2..4) }[room_type]

    base_price = { "single" => 150, "double" => 250, "triple" => 350, "suite" => 600 }[room_type]
    price = (base_price + rand(-30..80) + (hotel.stars - 3) * 80).round(-1).clamp(80, 1500)

    Room.create!(
      hotel: hotel,
      number: number,
      room_type: room_type,
      capacity: capacity,
      price_per_night: price,
      description: ROOM_DESCRIPTIONS.sample
    )
  end

  hotel
end

# ── Reservations, Guests & Assignments ──────────────────────────────────────

puts "Criando reservas e hóspedes..."

hotels.each do |hotel|
  rooms = hotel.rooms.to_a

  reservation_count = rand(55..75)

  reservation_count.times do
    check_in  = Date.today - rand(180) + rand(60)
    nights    = rand(1..14)
    check_out = check_in + nights

    status = case rand(100)
             when  0..14 then "pending"
             when 15..39 then "confirmed"
             when 40..59 then "checked_in"
             when 60..79 then "checked_out"
             else             "cancelled"
             end

    reservation = Reservation.create!(
      hotel: hotel,
      check_in: check_in,
      check_out: check_out,
      status: status,
      notes: rand(3) == 0 ? ["Lua de mel", "Aniversário", "Viagem de negócios", "Férias em família", nil].sample : nil
    )

    # Assign 1-3 rooms per reservation
    room_qty = rand(1..3)
    selected_rooms = rooms.sample(room_qty)
    selected_rooms.each { |r| ReservationRoom.create!(reservation: reservation, room: r) }

    # Add 1-5 guests per reservation
    guest_count = rand(1..5)
    guest_count.times do
      name    = random_name
      doc_type = Guest::DOCUMENT_TYPES.sample

      guest = Guest.create!(
        reservation: reservation,
        name: name,
        email: rand(4) > 0 ? random_email(name) : nil,
        phone: rand(3) > 0 ? "(#{rand(11..99)}) 9#{rand(1000..9999)}-#{rand(1000..9999)}" : nil,
        document: random_document(doc_type),
        document_type: doc_type
      )

      # Assign guest to a room ~75% of the time
      if selected_rooms.any? && rand(4) > 0
        GuestRoom.create!(guest: guest, room: selected_rooms.sample)
      end
    end
  end
end

# ── Summary ──────────────────────────────────────────────────────────────────

puts ""
puts "✓ Seeds criados com sucesso!"
puts "  Hotéis:   #{Hotel.count}"
puts "  Quartos:  #{Room.count}"
puts "  Reservas: #{Reservation.count}"
puts "  Hóspedes: #{Guest.count}"
puts ""
puts "Status das reservas:"
Reservation::STATUSES.each do |s|
  puts "  #{s.ljust(15)} #{Reservation.where(status: s).count}"
end
puts ""
puts "Tipos de quartos:"
Room::TYPES.each do |t|
  puts "  #{t.ljust(10)} #{Room.where(room_type: t).count}"
end
