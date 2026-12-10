require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/todo' do
      @todos = db.execute('SELECT todos.*, categories.name AS category_name FROM todos INNER JOIN categories ON todos.category_id = categories.id')
      ap @todos
      
      erb(:"todos/index")
    end

    get '/categories' do
      @categories = db.execute('SELECT * FROM categories')
      ap @categories
      erb(:"categories/index")
    end
    
    get '/todo/new' do
      @categories = db.execute('SELECT * FROM categories')
      erb(:"todos/new")
    end

    get '/todo/:id' do |id|
      @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first
      @category = db.execute('SELECT * FROM categories WHERE id = ?', @todo['category_id']).first
      ap @todo
      ap @category
      erb(:"todos/show")
    end

    get '/categories/:id' do |id|
      @category = db.execute('SELECT * FROM categories WHERE id = ?', id).first
      @todo = db.execute('SELECT * FROM todos WHERE category_id = ?', id)
      erb(:"categories/show")
    end

    post '/todo' do
      name = params['ToDO_name']
      description = params['ToDO_description']
      category_id = params['category_id']

      db.execute("INSERT INTO todos (name, description, category_id) VALUES (?, ?, ?)", [name, description, category_id])

      redirect('/todo')
    end
    
    post '/todo/:id/complete' do |id|
      db.execute("UPDATE todos SET completed = 1 WHERE id = ?", [id])
      redirect('/todo')
    end

    post '/todo/:id/incomplete' do |id|
      db.execute("UPDATE todos SET completed = 0 WHERE id = ?", [id])
      redirect('/todo')
    end

    post '/todo/:id/delete' do |id|
      db.execute("DELETE FROM todos WHERE id = ?", [id])
      redirect('/todo')
    end

    get '/todo/:id/edit' do |id|
      @todo = db.execute("SELECT * FROM todos WHERE id = ?", id).first
      @categories = db.execute('SELECT * FROM categories')
      erb(:"todos/edit")
    end

    post '/todo/:id/update' do |id|
      name = params['ToDO_name'] 
      description = params['ToDO_description']
      category_id = params['category_id']

      db.execute("UPDATE todos SET name = ?, description = ?, category_id = ? WHERE id = ?", [name, description, category_id, id])

      redirect('/todo')
    end

end