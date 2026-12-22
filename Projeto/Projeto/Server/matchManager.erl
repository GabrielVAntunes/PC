%Módulo matchManager, este módulo será responsável por gerir as partidas em simultaneo e o que acontece durante as partidas
-module(matchManager).
-export([match/2, initMatch/1]).

match(P1, P2) -> matchSetup(P1, P2).

matchSetup({Pid1, Player1}, {Pid2, Player2}) ->

    PlayerSize = 70,

    {SpawnPoint1, SpawnPoint2} = getSpawnPoints(PlayerSize),

    Player1Map = playerSetup(Player1, SpawnPoint1),
    Player2Map = playerSetup(Player2, SpawnPoint2),

    Players = #{
        Pid1 => Player1Map,
        Pid2 => Player2Map
    },

    register(game_loop, spawn(fun() -> initMatch(Players) end )).

%TODO: Terminar o que faltar no playerSetup
playerSetup(UserName, SpawnPoint) ->
    Keys = #{"w" => false, "s" => false, "a" => false, "d"=> false},
    PlayerMap = #{
        player => UserName,
        spawnPoint => SpawnPoint,
        position => SpawnPoint,
        movementSpeed => {0, 0},
        bulletSpeed => 6,  
        pressedKeys => Keys,
        effects => 0,
        score => 0
    },
    PlayerMap.

getSpawnPoints(PlayerSize) -> 
    Width = 1600,
    Heigth = 900,

    SpawnPoints1 = {{0 + 2 * PlayerSize, Heigth - 2 * PlayerSize}, {Width - 2 * PlayerSize, 0 + 2 * PlayerSize}},
    SpawnPoints2 = {{0 + 2 * PlayerSize, 0 + 2 * PlayerSize}, {Width - 2 * PlayerSize, Heigth - 2 * PlayerSize}},

    case rand:uniform(2) of
        1 -> SpawnPoints1;
        2 -> SpawnPoints2
    end.

initMatch(Players) -> 
    io:format("initMatch"),
    NumItems = 4,

    Pids = maps:keys(Players),
    Items = generateItems(NumItems, []),

    MatchInfo = #{
        players => Players,
        items => Items,
        bullets => []
        },

    [PPid ! {match_started, MatchInfo, self()} || PPid <- Pids],
    MatchPid = self(),
    register(item_handler, spawn(fun() -> itemHandler(Items) end)),
    register(key_handler, spawn(fun() -> keyHandler(Players) end)),
    register(timer, spawn(fun() -> timerFunc(MatchPid, 120000, timeout) end)),
    gameLoop(MatchInfo).

%TODO: Desenvolver gameloop
gameLoop(MatchInfo) ->
    Players = maps:get(players, MatchInfo),
    Pids = maps:keys(Players),

    receive
        {timeout} -> 
            Players = maps:get(players, MatchInfo),
            % Pids = maps:keys(Players),
            sendMatchResults(maps:to_list(Players));
        {keys_update, NewPressedKeys, From} ->

            NewPlayer = maps:get(From, Players),
            NewPlayer1 = maps:put(pressedKeys, NewPressedKeys, NewPlayer),
            NewPlayers = maps:put(From, NewPlayer1, Players),

            NewMatchInfo = maps:put(players, NewPlayers, MatchInfo),
            NewMatchInfo1 = simulation(NewMatchInfo),
            gameLoop(NewMatchInfo1);
        {spawn_item, Item} ->
            % TODO: adicionar item ao MatchInfo e continuar
            gameLoop(MatchInfo);
        {player_left, From} ->
            % TODO: remover player do MatchInfo e continuar
            gameLoop(MatchInfo);

        {shoot, X, Y, From} ->
            io:format(">> Shoot de ~p com coordenadas ~p~n", [From, {X, Y}]),
            X1 = list_to_integer(X),
            Y1 = list_to_integer(Y),
            
            case maps:is_key(From, Players) of
                true ->
                    Player = maps:get(From, Players),
                    BulletSpeed = maps:get(bulletSpeed, Player),
                    {PX, PY} = maps:get(position, Player),
    
                    Angle = math:atan2(Y1 - PY, X1 - PX),

                    BulletId = erlang:unique_integer([monotonic, positive]),

                    Bullet = #{
                        id => BulletId,
                        pidShooter => From,
                        position => {PX , PY},
                        speed => BulletSpeed,
                        angle => Angle
                    },

                    Bullet1 = newDistanceBullet2(Bullet),

                    BulletJournal = maps:get(bullets, MatchInfo),
                    NewBulletJournal = [Bullet1 | BulletJournal],
                    NewMatchInfo = maps:put(bullets, NewBulletJournal, MatchInfo),

                    gameLoop(NewMatchInfo);
                    
                false -> 
                    gameLoop(MatchInfo)

            end;

        {score_update, From, Score} ->

            Player = maps:get(From, Players),
            CurrScore = maps:get(score, Player),
            NewPlayer = maps:put(score, CurrScore + Score, Player),
            NewPlayers = maps:put(From, NewPlayer, Players),
            NewMatchInfo = maps:put(players, NewPlayers, MatchInfo),
            gameLoop(NewMatchInfo)

    after 30 ->
        %io:format("Enviado after 1000 ~p~n", [MatchInfo]),
        NewMatchInfo = simulation(MatchInfo),
        % Envia atualização para cada jogador
        NewPlayers = maps:get(players, NewMatchInfo),
        [{Pid, _}, {Pid2, _}] = maps:to_list(NewPlayers),
        Pid ! {game_state_update, NewMatchInfo},
        Pid2 ! {game_state_update, NewMatchInfo},
        % io:format("Enviei depois de simular: ~p~n", [NewMatchInfo]),
        gameLoop(NewMatchInfo)
    end.



simulation(MatchInfo) ->

    Players = maps:get(players, MatchInfo),
    NewPlayers = checkPressedKeys(maps:to_list(Players), #{}),

    NewPlayers2 = checkOutOfBounds(maps:to_list(NewPlayers)),
    BulletList = maps:get(bullets, MatchInfo),

    NewBulletList = updateBullets(NewPlayers2, BulletList, []),
    NewBulletList2 = checkOutOfBoundsBullets(NewBulletList, []),

    MatchInfo2 = maps:put(bullets, NewBulletList, MatchInfo),
    maps:put(players, NewPlayers2, MatchInfo2).

%TODO: Lançar avisos que já passou metade do tempo e depois fazer contagem regressiva nos ultimos 10 segundos
timerFunc(Time) ->
    timer:sleep(Time).
timerFunc(From, Time, Message) ->
    case Message of
        timeout ->
            timer:sleep(Time),
            From ! {timeout},
            item_handler ! {timeout},
            key_handler ! {timeout};

        _ ->
            timer:sleep(Time)
    end.

generateItems(0, Items) -> Items;
generateItems(NumItems, Items) ->

    case rand:uniform(4) of
        1 -> generateItems(NumItems - 1, [{green, false, {0,0}} | Items]);
        2 -> generateItems(NumItems - 1, [{orange, false, {0,0}} | Items]);
        3 -> generateItems(NumItems - 1, [{blue, false, {0,0}} | Items]);
        4 -> generateItems(NumItems - 1, [{red, false, {0,0}} | Items])
    end. 

itemHandler([]) -> 
    ok;
itemHandler([H | Items]) -> 
    timerFunc(rand:uniform(10000)),
    timerFunc(20000),
    receive
        {timeout} ->
            ok

        after 10 ->
            game_loop ! {spawn_item, H},
            itemHandler(Items)
    end.
    

keyHandler(Players) ->
    receive 
        {key_updated, Key, Status, From} ->
            io:format(">> Recebido key_updated de ~p com tecla \"~s\" = \"~s\"~n", [From, Key, Status]),
            io:format(">> Players atuais: ~p~n", [maps:keys(Players)]),

            case maps:is_key(From, Players) of
                true ->
                    Player = maps:get(From, Players),
                    PressedKeys = maps:get(pressedKeys, Player),

                    PlayersUpdated = helperKeyHandler(Key, Status, PressedKeys, Player, From, Players),
                    NewPlayer = maps:get(From, PlayersUpdated),
                    NewPressedKeys = maps:get(pressedKeys, NewPlayer),
                    io:format("Vou enviar players updated: ~p~n", [PlayersUpdated]),
                    game_loop ! {keys_update, NewPressedKeys, From},

                    keyHandler(PlayersUpdated);
                false ->
                    io:format(">> [AVISO] O processo ~p não está no mapa Players!~n", [From]),
                    keyHandler(Players)
            end;

        {leave, From} -> 
            game_loop ! {player_left, From},
            keyHandler(maps:remove(From, Players));  % Remove da lista de jogadores se sair

        {timeout} ->
            ok
    end.



helperKeyHandler(Key, Status, PressedKeys, Player, From, Players) ->
    %io:format("Antes update pressedKeys: ~p~n", [PressedKeys]),
    BoolStatus = case Status of
        "true" -> true;
        "false" -> false;
        _ -> 
            false
    end,
    NewPressedkeys = maps:put(Key, BoolStatus, PressedKeys),
    %io:format("Depois update pressedKeys: ~p~n", [NewPressedkeys]),
    %game_loop ! {keys_update, From},
    NewPlayer = maps:put(pressedKeys, NewPressedkeys, Player),
    NewPlayers = maps:put(From, NewPlayer, Players),
    %game_loop ! {keys_update, NewPlayers},
    NewPlayers.


sendMatchResults([{Player1, Player1Map}, {Player2, Player2Map}]) -> 
    io:format(">> Enviando resultados da partida!~n"),
    Player1Score = maps:get(score, Player1Map),
    Player2Score = maps:get(score, Player2Map),
    Player1UName = maps:get(player, Player1Map),
    Player2UName = maps:get(player, Player2Map),

    if 
        Player1Score > Player2Score ->
            Player1 ! {match_won, Player1UName},
            Player2 ! {match_lost, Player2UName};
        Player2Score > Player1Score -> 
            Player2 ! {match_won, Player2UName},
            Player1 ! {match_lost, Player1UName};
        true -> 
            Player1 ! {match_tie, Player1UName},
            Player2 ! {match_tie, Player2UName}
    end.

%TODO: Ainda vão faltar coisas para dar update
checkPressedKeys([], NewPlayers) -> NewPlayers;
checkPressedKeys([{From, PlayerInfo} | T], Players) ->

%   player => UserName,
%         spawnPoint => SpawnPoint,
%         position => SpawnPoint,
%         movementSpeed => {0, 0},
%         bulletSpeed => 10,  
%         pressedKeys => Keys,
%         effects => 0

    PressedKeys = maps:get(pressedKeys, PlayerInfo),
    {X,Y} = maps:get(position, PlayerInfo),
    {SpeedX, SpeedY} = maps:get(movementSpeed, PlayerInfo),

    {NewSpeedX, NewSpeedY} = keysActions(SpeedX, SpeedY, maps:to_list(PressedKeys)),

    {NewX, NewY} = {X + NewSpeedX, Y + NewSpeedY},

    PlayerInfo2 = maps:put(position, {NewX, NewY}, PlayerInfo),
    NewPlayerInfo = maps:put(movementSpeed, {NewSpeedX, NewSpeedY}, PlayerInfo2),

    Result = maps:put(From, NewPlayerInfo, Players),

    checkPressedKeys(T, Result).


keysActions(SpeedX, SpeedY, []) ->
    {SpeedX, SpeedY};
keysActions(SpeedX, SpeedY, [{Key, Status} | T]) ->
    MaxSpeed = 5,
    MinSpeed = -5,
    %io:format(">> Tecla: ~s, Status: ~s~n", [Key, Status]),
    %io:format(">> Velocidade antes: ~p, ~p~n", [SpeedX, SpeedY]),

    {NewSpeedX, NewSpeedY} =
        case {Key, Status} of
            {"w", true} when SpeedY > MinSpeed ->
                {SpeedX, SpeedY - 0.5};
            {"s", true} when SpeedY < MaxSpeed ->
                {SpeedX, SpeedY + 0.5};
            {"a", true} when SpeedX > MinSpeed ->
                {SpeedX - 0.5, SpeedY};
            {"d", true} when SpeedX < MaxSpeed ->
                {SpeedX + 0.5, SpeedY};
            _ ->
                {SpeedX, SpeedY}
        end,
    %io:format(">> Velocidade depois: ~p, ~p~n", [NewSpeedX, NewSpeedY]),

    keysActions(NewSpeedX, NewSpeedY, T).

checkOutOfBounds([{From1, PlayerInfo1}, {From2, PlayerInfo2}]) ->

    {Width, Height} = {1600, 900},
    PlayerSize = 65,

    {SpawnX1, SpawnY1} = maps:get(spawnPoint, PlayerInfo1),
    {X1, Y1} = maps:get(position, PlayerInfo1),
    {SpeedX1, SpeedY1} = maps:get(movementSpeed, PlayerInfo1),

    {NewSpeedX1, NewSpeedY1, NewX1, NewY1} =
        if
            X1 - PlayerSize < 0; 
            X1 + PlayerSize > Width;
            Y1 - PlayerSize < 0; 
            Y1 + PlayerSize > Height ->
                game_loop ! {score_update, From2, 2},
                {0, 0, SpawnX1, SpawnY1};
            true ->
                {SpeedX1, SpeedY1, X1, Y1}
        end,

    {SpawnX2, SpawnY2} = maps:get(spawnPoint, PlayerInfo2),
    {X2, Y2} = maps:get(position, PlayerInfo2),
    {SpeedX2, SpeedY2} = maps:get(movementSpeed, PlayerInfo2),

    {NewSpeedX2, NewSpeedY2, NewX2, NewY2} =
        if
            X2 - PlayerSize < 0; 
            X2 + PlayerSize > Width;
            Y2 - PlayerSize < 0; 
            Y2 + PlayerSize > Height ->
                game_loop ! {score_update, From1, 2},
                {0, 0, SpawnX2, SpawnY2};
            true ->
                {SpeedX2, SpeedY2, X2, Y2}
        end,

    PlayerInfo1Updated = maps:put(position, {NewX1, NewY1}, PlayerInfo1),
    PlayerInfo2Updated = maps:put(position, {NewX2, NewY2}, PlayerInfo2),
    PlayerInfo1Updated2 = maps:put(movementSpeed, {NewSpeedX1, NewSpeedY1}, PlayerInfo1Updated),
    PlayerInfo2Updated2 = maps:put(movementSpeed, {NewSpeedX2, NewSpeedY2}, PlayerInfo2Updated),

    #{
        From1 => PlayerInfo1Updated2,
        From2 => PlayerInfo2Updated2
    }.

updateBullets(_Players, [], BulletList) ->
    lists:reverse(BulletList);

updateBullets(Players, [Bullet | T], BulletList) ->
    Bullet1 = newDistanceBullet(Bullet),

    Colisions = checkBulletCollision(Bullet1, maps:to_list(Players), []),
    [game_loop ! {score_update, From, 1} || {From} <- Colisions],

    case Colisions of
        [] -> 
            updateBullets(Players, T, [Bullet1 | BulletList]);
        _ ->
            updateBullets(Players, T, BulletList)
    end.


checkBulletCollision(Bullet, [], Colisions) -> 
    Colisions;
checkBulletCollision(Bullet, [{Player, PlayerInfo} | Tail], Colisions) ->

    Shooter = maps:get(pidShooter, Bullet),
    {BX, BY} = maps:get(position, Bullet),
    {PX, PY} = maps:get(position, PlayerInfo),
    PlayerRadius = 32,  

    DistSq = (BX - PX) * (BX - PX) + (BY - PY) * (BY - PY),

    if
        DistSq =< PlayerRadius * PlayerRadius ->
            checkBulletCollision(Bullet, Tail, [{Shooter} | Colisions]);
        true ->
            checkBulletCollision(Bullet, Tail, Colisions)
    end.

newDistanceBullet(Bullet) ->

    {PX, PY} = maps:get(position, Bullet),
    Speed = maps:get(speed, Bullet),
    Angle = maps:get(angle, Bullet),

    NewX = round(PX + Speed * math:cos(Angle)),
    NewY = round(PY + Speed * math:sin(Angle)),

    maps:put(position, {NewX, NewY}, Bullet).

newDistanceBullet2(Bullet) ->

    {PX, PY} = maps:get(position, Bullet),
    Angle = maps:get(angle, Bullet),

    NewX = round(PX + 80 * math:cos(Angle)),
    NewY = round(PY + 80 * math:sin(Angle)),

    maps:put(position, {NewX, NewY}, Bullet).

checkOutOfBoundsBullets([], NewBulletList) ->
    NewBulletList;
checkOutOfBoundsBullets([Bullet | T], NewBulletList) ->

    {X, Y} = maps:get(position, Bullet),
    {Width, Height} = {1600, 900},

    if
        X < -10; 
        X > Width + 10;
        Y < -10; 
        Y > Height + 10 ->
            checkOutOfBoundsBullets(T, NewBulletList);
        true ->
            checkOutOfBoundsBullets(T, [Bullet | NewBulletList])
    end.