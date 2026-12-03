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
      @todos = db.execute('SELECT * FROM todos')
      ap @todos
      erb(:"todos/index")
    end
    get '/todo/new' do
      erb(:"todos/new")
    end
    get '/todo/:id' do
      id = params['id']
      @todo = db.execute("SELECT * FROM todos WHERE id = ?", [id]).first
      erb(:"todos/show")
    end
    post '/todo' do
      name = params['ToDO_name']
      description = params['ToDO_description']

      db.execute("INSERT INTO todos (name, description) VALUES (?, ?)", [name, description])

      redirect('/todo')
    end
    
    post '/todo/:id/complete' do
      id = params['id']
      db.execute("UPDATE todos SET completed = 1 WHERE id = ?", [id])
      redirect('/todo')
    end

    post '/todo/:id/incomplete' do
      id = params['id']
      db.execute("UPDATE todos SET completed = 0 WHERE id = ?", [id])
      redirect('/todo')
    end

    post '/todo/:id/delete' do
      id = params['id']
      db.execute("DELETE FROM todos WHERE id = ?", [id])
      redirect('/todo')
    end
    get '/todo/:id/edit' do
      id = params['id']
      @todo = db.execute("SELECT * FROM todos WHERE id = ?", [id]).first
      erb(:"todos/edit")
    end

    post '/todo/:id/update' do
      id = params['id']
      name = params['ToDO_name']
      description = params['ToDO_description']

      db.execute("UPDATE todos SET name = ?, description = ? WHERE id = ?", [name, description, id])

      redirect('/todo')
    end

end
