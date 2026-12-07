require "csv"
require "sqlite3"

class CarImporter
  def initialize(db_path: "db/car_dealership.sqlite3")
    @db = SQLite3::Database.new(db_path)
    @db.execute("PRAGMA foreign_keys = ON;")
    create_tables
  end

  def create_tables
    @db.execute <<-SQL
      CREATE TABLE IF NOT EXISTS dealers (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      );
    SQL

    @db.execute <<-SQL
      CREATE TABLE IF NOT EXISTS cars (
        id INTEGER PRIMARY KEY,
        make TEXT NOT NULL,
        model TEXT NOT NULL,
        price REAL NOT NULL,
        dealer_id INTEGER,
        FOREIGN KEY (dealer_id) REFERENCES dealers(id)
      );
    SQL

    @db.execute("CREATE INDEX IF NOT EXISTS index_cars_make ON cars(make);")
    @db.execute("CREATE INDEX IF NOT EXISTS index_cars_dealer_id ON cars(dealer_id);")
  end

  def import_dealers_from_csv(file_path)
    CSV.foreach(file_path, headers: true).with_index(2) do |row, line_num|
      id = integer_value(row["id"])
      name = row["name"]&.strip

      if id.nil? || name.nil? || name.empty?
        warn "Skipping bad dealer row at line #{line_num}: #{row.to_h}"
        next
      end

      @db.execute("INSERT OR REPLACE INTO dealers (id, name) VALUES (?, ?)", [id, name])
    end
  end

  def import_cars_from_csv(file_path)
    CSV.foreach(file_path, headers: true).with_index(2) do |row, line_num|
      id = integer_value(row["id"])
      make = row["make"]&.strip
      model = row["model"]&.strip
      price = float_value(row["price"])
      dealer_id = integer_value(row["dealer_id"])

      if id.nil? || make.nil? || make.empty? || model.nil? || model.empty? || price.nil? || price <= 0 || dealer_id.nil?
        warn "Skipping bad car row at line #{line_num}: #{row.to_h}"
        next
      end

      insert_car(id, make, model, price, dealer_id, line_num, row)
    end
  end

  def average_price_per_make
    result = @db.execute(<<-SQL)
      SELECT make, AVG(price) AS average_price
      FROM cars
      GROUP BY make
      ORDER BY make;
    SQL

    result.each do |row|
      puts "#{row[0]}: #{row[1].round(2)}"
    end

    result
  end

  def dealers_without_cars
    result = @db.execute(<<-SQL)
      SELECT dealers.name
      FROM dealers
      LEFT JOIN cars ON dealers.id = cars.dealer_id
      WHERE cars.id IS NULL;
    SQL

    result.each do |row|
      puts row.join(": ")
    end

    result
  end

  def close
    @db.close
  end

  private

  def insert_car(id, make, model, price, dealer_id, line_num, row)
    @db.execute(
      "INSERT OR REPLACE INTO cars (id, make, model, price, dealer_id) VALUES (?, ?, ?, ?, ?)",
      [id, make, model, price, dealer_id]
    )
  rescue SQLite3::ConstraintException => e
    warn "Skipping bad car row at line #{line_num} (#{e.message}): #{row.to_h}"
  end

  def integer_value(raw)
    Integer(raw.to_s.strip)
  rescue ArgumentError
    nil
  end

  def float_value(raw)
    Float(raw.to_s.strip)
  rescue ArgumentError
    nil
  end
end
