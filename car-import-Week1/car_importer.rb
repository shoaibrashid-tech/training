require "csv"
require "sqlite3"

class CarImporter
    def initialize(db_path: "db/car_dealership.sqlite3")
        @db = SQLite3::Database.new(db_path)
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
                make TEXT,
                model TEXT,
                price INTEGER,
                dealer_id INTEGER,
                FOREIGN KEY(dealer_id) REFERENCES dealers(id)
            );
        SQL
        @db.execute("CREATE INDEX index_cars_make ON cars(make);")
        @db.execute("CREATE INDEX index_cars_dealer_id ON cars(dealer_id);")
    end
    def import_dealers_from_csv(file_path)
        CSV.foreach(file_path, headers: true) do |row|
            @db.execute("INSERT INTO dealers (id, name) VALUES (?, ?)", 
                [row["id"], row["name"]]
            )   
        end
    end
    def import_cars_from_csv(file_path)
        CSV.foreach(file_path, headers: true) do |row|
            @db.execute("INSERT INTO cars (id, make, model, price, dealer_id) VALUES (?, ?, ?, ?, ?)", 
                [row["id"], row["make"], row["model"], row["price"].to_f, row["dealer_id"]]
            )
        end
    end
    def close
        @db.close
    end
    def average_price_per_make
        result = @db.execute("SELECT make, AVG(price) as average_price 
        FROM cars 
        GROUP BY make")
        result.each do |row|
            puts row.join(": ")
        end
    end
    def dealers_without_cars
        result = @db.execute("SELECT dealers.name 
        FROM dealers 
        LEFT JOIN cars ON dealers.id = cars.dealer_id 
        WHERE cars.id IS NULL")
        result.each do |row|
            puts row.join(": ")
        end
    end
end