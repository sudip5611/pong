push = require 'push'

window_width = 1280
window_height = 720

virtual_width = 432
virtual_height = 243

paddlespeed = 150
difficulty = 'not selected'
bot_reaction = 0.7

function love.load()
    love.graphics.setDefaultFilter('nearest','nearest')

    push:setupScreen(virtual_width, virtual_height,window_width,window_height,{
        resizable=true,
        vsync=true,
        fullscreen=false
    })

    math.randomseed(os.time())

    -- fonts
    largefont = love.graphics.newFont('font.ttf', 25)
    smallfont = love.graphics.newFont('font.ttf', 8)
    fpsfont = love.graphics.newFont('font.ttf', 7)
    
    --playerscores
    player1score = 0
    player2score = 0
    gamestate = 'start'
    servingplayer = 1
    
    -- paddle1
    player1x = 10
    player1y = 10
    player1w = 8
    player1h = 20

    -- paddle2
    player2x = virtual_width - 18
    player2y = virtual_height - 30
    player2w = 8
    player2h = 20

    -- ball
    ballx = virtual_width/2 - 2
    bally = virtual_height/2 - 2
    ballw = 4
    ballh = 4
    balldx = 0
    balldy = 0

    -- sounds
    sounds = {
        ['paddle_hit'] = love.audio.newSource('sounds/paddle.wav', 'static'),
        ['wall_hit'] = love.audio.newSource('sounds/wall.wav', 'static'),
        ['game_over'] = love.audio.newSource('sounds/gameover.wav', 'static'),
        ['score'] = love.audio.newSource('sounds/score.wav', 'static'),
        ['score2'] = love.audio.newSource('sounds/score2.wav', 'static'),
        ['won'] = love.audio.newSource('sounds/won.wav', 'static')
    }

end

function love.resize(w,h)
    push:resize(w,h)
end

function collision(px,py,pw,ph)
    if ballx >= px + pw or px >= ballx + ballw then
        return false
    end

    if bally >= py + ph or py >= bally + ballh then
        return false
    end

    return true
end


function love.update(dt)

    if gamestate == 'play' then

        -- collision with paddle
        if collision(player1x, player1y, player1w, player1h) then
            balldx = -balldx * 1.05
            if balldy < 0 then
                balldy = -math.random(10,150)
            else
                balldy = math.random(10,150)
            end
            ballx = player1x + player1w
            sounds['paddle_hit']:play()
        end

        if collision(player2x, player2y, player2w, player2h) then
            balldx = -balldx * 1.05
            if balldy < 0 then
                balldy = -math.random(10,150)
            else
                balldy = math.random(10,150)
            end
            ballx = player2x - ballw
            sounds['paddle_hit']:play()
        end

        -- collision with wall
        if bally <= 0 then
            bally = 0
            balldy = -balldy
            sounds['wall_hit']:play()
        end

        if bally + ballh >= virtual_height then
            bally = virtual_height - ballh
            balldy = -balldy
            sounds['wall_hit']:play()
        end

        -- scoring
        if ballx < 0 then
            player2score = player2score + 1
            sounds['score']:play()
            servingplayer = 1
            resetball()
            gamestate = 'serve'
        end

        if ballx > virtual_width then
            player1score = player1score + 1
            sounds['score2']:play()
            servingplayer = 2
            resetball()
            gamestate = 'serve'
        end

        if player1score == 10 or player2score == 10 then
            gamestate = 'end'
            if player1score == 10 then
                sounds['game_over']:play()
            elseif player2score == 10 then
                sounds['won']:play()
            end
        end

        -- ball movement
        ballx = ballx + balldx * dt
        bally = bally + balldy * dt 
    end

    -- paddle movemnts
    if love.keyboard.isDown('w') then
        player1y = math.max( 0, player1y - paddlespeed * dt)
    elseif love.keyboard.isDown('s') then
        player1y = math.min( virtual_height - player1h , player1y + paddlespeed* dt)
    end

    -- if love.keyboard.isDown('up') then
    --     player2y = math.max( 0, player2y - paddlespeed * dt)
    -- elseif love.keyboard.isDown('down') then
    --     player2y = math.min( virtual_height - player2h , player2y + paddlespeed* dt)
    -- end

    if balldx > 0 and ballx > virtual_width * bot_reaction then
        if bally + ballh/2 < player2y + player2h/2 then
            player2y = math.max( 0, player2y - paddlespeed * dt)
        elseif bally + ballh/2 > player2y + player2h/2 then
            player2y = math.min( virtual_height - player2h , player2y + paddlespeed* dt)
        end
    end
    
end

function resetball()
    ballx = (virtual_width - ballw)/2
    bally = (virtual_height - ballh)/2
    balldx = math.random(2) == 1 and 100 or -100
    balldy = math.random(-50,50)
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()

    elseif gamestate == 'start' then
        if key == '1' then
            bot_reaction = 0.70
            difficulty = 'Easy'
            gamestate = 'serve'

        elseif key == '2' then
            bot_reaction = 0.55
            difficulty = 'Medium'
            gamestate = 'serve'

        elseif key == '3' then
            bot_reaction = 0.4
            difficulty = 'Hard'
            gamestate =  'serve'
        end
        
    elseif gamestate == 'serve' then 
        if key =='enter' or key == 'return' then
            gamestate = 'play'
            balldy = math.random(-50,50)

            if servingplayer == 1 then
                balldx = math.random(100,150)

            else 
                balldx = -math.random(100,150)
            end
        end
        
    elseif gamestate == 'end' then
        if key == 'enter' or key == 'return' then
            player1score = 0
            player2score = 0
            servingplayer = 1
            difficulty = 'not selected'
            bot_reaction = 0.7
            resetball()
            gamestate = 'start'
        end    
    end  
    
end

function love.draw()
    push:start()
    love.graphics.clear(5/255,5/255,35/255,1)
    love.graphics.setFont(largefont)
    love.graphics.print(tostring(player1score), virtual_width/2 - 60 , virtual_height/2 - 10)
    love.graphics.print(tostring(player2score), virtual_width/2 + 35 , virtual_height/2 - 10)
    
    -- paddle 1
    love.graphics.rectangle('fill', player1x, player1y, player1w, player1h)

    -- paddle 2
    love.graphics.rectangle('fill', player2x, player2y, player2w, player2h)

    -- ball
    love.graphics.rectangle('fill', ballx, bally, ballw, ballh)

    love.graphics.setFont(smallfont)
    love.graphics.printf('Player', 0, 30, virtual_width/2, 'center')
    love.graphics.printf('BOT', virtual_width/2, 30, virtual_width/2, 'center')

    displayfps()

    if gamestate == 'start' then
        love.graphics.printf('Choose Difficulty', 0, 5, virtual_width, 'center')
        love.graphics.printf('1 - Easy', 0, 15, virtual_width, 'center')
        love.graphics.printf('2 - Medium', 0, 25, virtual_width, 'center')
        love.graphics.printf('3 - Hard', 0, 35, virtual_width, 'center')

    elseif gamestate == 'serve' then
        if servingplayer == 1 then
            love.graphics.printf('Bot To Serve', 0, 5, virtual_width, 'center')
        else
            love.graphics.printf('Player To Serve', 0, 5, virtual_width, 'center')
        end
    elseif gamestate == 'end' then
        love.graphics.setFont(smallfont)
        if player1score == 10 then
            love.graphics.printf('GAME OVER! YOU WON.', 0, virtual_height - 30, virtual_width, 'center')
            love.graphics.printf('Press Enter To Restart', 0, virtual_height - 20 , virtual_width, 'center')
            
        else
            love.graphics.printf('GAME OVER! YOU LOSE.', 0, virtual_height - 30, virtual_width, 'center')
            love.graphics.printf('Press Enter To Restart', 0, virtual_height - 20 , virtual_width, 'center')
            
        end
    end

    push:finish()
end



function displayfps()
    love.graphics.setFont(fpsfont)
    love.graphics.setColor(0,1,0,1)
    love.graphics.print('FPS: ' .. tostring(love.timer.getFPS()), 5, 10)
    love.graphics.setColor(255/255,204/255,102/255,1)
    love.graphics.printf('Difficulty : ' .. difficulty, 0, virtual_height - 10, virtual_width, 'center')
    love.graphics.setColor(1,1,1,1)
end