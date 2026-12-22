% Módulo gameServer.erl, vai funcionar como o "esqueleto" que liga todos os processos necessários para o jogo 
-module(gameServer).
-import(accountManager, [accountsManagement/1, createAccount/4, deleteAccount/4, login/4, logout/3]).
-import(fileManager, [fileManagement/0]).
-import(matchManager, [lobby/0, initMatch/1]).
-export([start/1, stop/1, server/1]).

start(Port) -> register(game_server, spawn(fun() -> server(Port) end)).

stop(Server) -> Server ! stop.

server(Port) ->

    Result = gen_tcp:listen(Port, [binary, {packet, line}]),
    FileName = "gameData.txt",

    case Result of 
        {ok, LSock} -> 

            case fileManager:readFile(FileName) of 

                {error, _} -> io:format("Ficheiro não encontrado.~n");

                Accounts ->
                register(lobby_manager, spawn(fun() -> lobby([]) end)),
                register(account_manager, spawn(fun() -> accountsManagement(Accounts) end)),
                register (file_manager, spawn(fun() -> fileManagement() end)),
                acceptor(LSock)

            end;

        {error, Reason} ->
            io:fwrite("Error generating socket\n"),
            Reason
    end.

% Possíveis returns do gen_tcp:accept(Socket):
%
% {ok, Socket} if a connection is established
% {error, closed} if ListenSocket is closed
% {error, timeout} if no connection is established within the specified time
% {error, system_limit} if all available ports in the Erlang emulator are in use

acceptor(LSock) ->
    case gen_tcp:accept(LSock) of
        {ok, Socket} -> 
            spawn(fun() -> acceptor(LSock) end),
            io:format(">> Conexão estabelecida!~n"),
            userAuth(Socket);
        {error, closed} -> true;
        {error, timeout} -> true;
        {error, system_limit} -> true
    end.
    % acceptor(LSock).

requestAM({Request, UName, PWord}) ->
    account_manager ! {Request, self(), UName, PWord},
    receive 
        {Answer, From} -> Answer    %FIXME: Acho que não é mesmo necessário receber o "From" nas mensagens
    end;
requestAM({Request, UName}) ->
    account_manager ! {Request, self(), UName},
    receive
        {Answer, From} -> Answer
    end;
requestAM(Request) -> 
    account_manager ! {Request, self()},
    receive
        {Answer, From} -> Answer
    end.

formatMessage(Result, Message) ->
    io_lib:format("{~p, ~p}~n", [Result, Message]).

userAuth(Socket) -> 
    receive 
        {tcp, _, Data} -> 
            io:format(">> Recebido: ~p~n", [Data]),

            CleanData =  re:replace(Data, "\\n|\\r", "", [global, {return, list}]),
            Message = string:split(CleanData, ",", all),

            %DEBUG
            io:format("Lista: ~p~n", [Message]),

            case Message of
                ["register", UName, PWord] -> 
                    case requestAM({register, UName, PWord}) of 
                        account_created -> 
                            gen_tcp:send(Socket, formatMessage("true", ">> Welcome! Your registration was successful.\n")),
                            % requestAM(saveData),
                            userAuth(Socket);
                        account_exists ->
                            gen_tcp:send(Socket, formatMessage("false", ">> This Username already exists. Try another one.\n")),
                            userAuth(Socket)
                    end;

                ["delete_account", UName, PWord] -> 
                    case requestAM({delete_account, UName, PWord}) of
                        account_deleted ->
                            gen_tcp:send(Socket, formatMessage("true", ">> Account successfully deleted! :( \n")),
                            requestAM(saveData),
                            userAuth(Socket); 
                        wrong_password -> 
                            gen_tcp:send(Socket, formatMessage("false", ">> Wrong Password.\n")),
                            userAuth(Socket)
                    end;

                ["login", UName, PWord] -> 
                    case requestAM({login, UName, PWord}) of
                        successfull_login ->
                            gen_tcp:send(Socket, formatMessage("true", ">> Login was successful.\n"));
                        already_online ->
                            gen_tcp:send(Socket, formatMessage("false", ">> This User is already logged in.\n"));
                        wrong_password ->
                            gen_tcp:send(Socket, formatMessage("false", ">> Wrong Password.\n"));
                        account_notFound ->
                            gen_tcp:send(Socket, formatMessage("false", ">> This Username does not exist.\n"))
                    end,
                    userAuth(Socket);

                ["logout", UName] ->
                    case requestAM({logout, UName}) of 
                        successfull_logout ->
                            gen_tcp:send(Socket, formatMessage("true", ">> Cya!\n")),
                            userAuth(Socket);
                        _ -> 
                            gen_tcp:send(Socket, formatMessage("false", ">> Something went wrong."))

                    end;

                ["top10"] ->

                    Top10 = requestAM(top10),
                    
                    SimplifiedTop10 = lists:flatten([io_lib:format("~s,~p,~p,~s;~n", [UserName, Lv, Strk, Stt])
                        || {UserName, {_, Lv, _, Strk, _, Stt}} <- Top10]),

                    io:format(">> Top10: ~p~n", [SimplifiedTop10]),
                    gen_tcp:send(Socket, SimplifiedTop10 ++ ["END\n"]),
            
                    userAuth(Socket);

                ["join_lobby", UName] ->
                    Level = requestAM({get_user_level, UName}),
                    lobby_manager ! {join_match, self(), UName, Level},
                    receive 
                        already_joined -> 
                            gen_tcp:send(Socket, formatMessage("false", ">> User already joined lobby.\n")),
                            userAuth(Socket);
                        joined_match ->
                            gen_tcp:send(Socket, formatMessage("true", ">> User joined Match.\n")),
                            MatchPid = getMatchPid(Socket, UName),
                            playerLoop(Socket, UName, MatchPid),
                            userAuth(Socket)
                    % after 5000 ->
                    %     gen_tcp:send(Socket, formatMessage("false", ">> Lobby join timeout.\n")),
                    %     userAuth(Socket)
                    end;
                             
                _ ->
                    gen_tcp:send(Socket, formatMessage("false", ">> Unknown command.\n")),
                    userAuth(Socket)
            end;

        _ -> userAuth(Socket)
    end.

lobby([]) ->
    receive
        {join_match, From ,UName, Level} -> 
            lobby([{From, UName, Level}])
    end;
lobby(Pids) ->
    receive 
        {join_match, From, UName, Level} -> 
            io:format(">> Debug Tentativa de entrar na partida: ~p, ~p, ~p~n", [From, UName, Level]),
            User = {From, UName, Level},
            case lists:member(User, Pids) of
                true -> From ! already_joined,
                    lobby(Pids);
                false ->  
                    case matchMaking([User | Pids]) of 
                        {ok, Player1, Player2} -> 
                            {From1, UName1, _} = Player1,
                            {From2, UName2, _} = Player2,
                            io:format(">> Debug Match Found: ~p, ~p, ~p, ~p~n", [From1, UName1, From2, UName2]),
                            % From ! formatMessage("true", ">> Match Found!"),
                            spawn(fun() -> matchManager:match({From1, UName1}, {From2, UName2}) end),
                            From1 ! joined_match,
                            From2 ! joined_match,
                            
                            Pids1 = lists:delete(Player1, Pids),
                            Pids2 = lists:delete(Player2, Pids1),
                            lobby(Pids2);
                        false -> 
                            %Caso não haja nenhuma combinação possivel voltamos a chamar o lobby para que ele espere por um novo Jogador
                            lobby([User | Pids])
                    end
            end
    end.
                
playerLoop(Socket, _UName, MatchPid) -> 
    receive 
        {match_won, UName} -> 

            gen_tcp:send(Socket, formatMessage("true",">> You won!\n")),
            account_manager ! {updateStreak, UName, 1},
            account_manager ! saveData;
        {match_lost, UName} -> 
            gen_tcp:send(Socket, formatMessage("false",">> You lost!\n")),
            account_manager ! {updateStreak, UName, 0},
            account_manager ! saveData;
        {match_tie, UName} -> 
            gen_tcp:send(Socket, formatMessage("false",">> Tie!\n"));

        {tcp, _, Data} -> 
            CleanData =  re:replace(Data, "\\n|\\r", "", [global, {return, list}]),
            KeyPressing = string:split(CleanData, ",", all),
            io:format(">> Recebido Key: ~p~n", [KeyPressing]),
            case KeyPressing of 
                ["key_pressed", Key, Value] ->
                    key_handler ! {key_updated, Key, Value, self()};
                ["shoot", X, Y] ->
                    io:format(">> [DEBUG] Enviando shoot: ~p, ~p~n", [X, Y]),
                    game_loop ! {shoot, X, Y, self()};
                X->
                    io:format(">> [AVISO] Recebido: ~p~n", [X]),
                    gen_tcp:send(Socket, formatMessage("false", ">> F\n"))

            end,

            playerLoop(Socket, _UName, MatchPid);

        {game_state_update, MatchInfo} -> 
            % io:format(">> Vou enviar game_state_update ~p~n", [MatchInfo]),
            NewPlayers = maps:get(players, MatchInfo),
            BulletList = maps:get(bullets, MatchInfo),
            sendGameState(Socket, maps:to_list(NewPlayers), BulletList),
            playerLoop(Socket, _UName, MatchPid);
        X ->
            io:format(">> [AVISO] Recebido: ~p~n", [X]),
            gen_tcp:send(Socket, formatMessage("false", ">> Something went wrong.\n"))
    end.

matchMaking([]) -> false;
matchMaking([_]) -> false;
matchMaking(Players) -> findMatch(Players).

%Funções auxiliares para facilitar a lógica de encontrar partidas possiveis
findMatch([]) -> false;
findMatch([H | T]) ->
    case findPair(H, T) of
        {ok, H2} -> {ok, H, H2};
        false -> findMatch(T)
    end.

findPair(_, []) -> false;
findPair(P1, [P2 | T]) ->
    case canJoin(P1, P2) of
        true -> {ok, P2};
        false -> findPair(P1, T)
    end.

canJoin(Player1, Player2) ->

    {_, _, Lv1} = Player1,
    {_, _, Lv2} = Player2,

    abs(Lv1 - Lv2) =< 1.

getMatchPid(Socket, UName) -> 
    receive 
        {match_started, MatchInfo, MatchPid} ->
            io:format(">> MatchPid: ~p, ~p~n", [MatchInfo, MatchPid]),
            gen_tcp:send(Socket, formatMessage("true",">> Match Started!!!\n")),
            Players = maps:to_list(maps:get(players, MatchInfo)),
            io:format(">> Players: ~p~n", [Players]),
            Items = maps:get(items, MatchInfo),
            sendGameState(Socket, Players, maps:get(bullets, MatchInfo)),
            %sendItems(Socket, Items),
            MatchPid;

        _ -> 
            gen_tcp:send(Socket, formatMessage("false", ">> Something went wrong."))
    end.        

textPlayers([], Text) ->
    Text;
textPlayers([{_Pid, PlayerMap} | T], Text) ->
    User = maps:get(player, PlayerMap),
    {X, Y} = maps:get(position, PlayerMap),
    Score = maps:get(score, PlayerMap, 0),
    Msg = io_lib:format("P,~s,~w,~w,~w;", [User, X, Y, Score]),
    textPlayers(T, [Text, Msg]).

textBullets([], Text) ->
    Text;
textBullets([Bullet | T], Text) ->
    {X, Y} = maps:get(position, Bullet),
    BulletId = maps:get(id, Bullet),
    Msg = io_lib:format("B,~w,~w,~w;", [X, Y, BulletId]),
    textBullets(T, [Text, Msg]).

sendGameState(Socket, Players, Bullets) ->
    TextPlayers = textPlayers(Players, []),
    TextAll = textBullets(Bullets, TextPlayers),
    gen_tcp:send(Socket, list_to_binary([TextAll, "\n"])).

%FIXME: Verificar lógica
sendItems(Socket, Items) ->
    sendItems(Socket, Items, 1).
sendItems(Socket, [], _Index) ->
    gen_tcp:send(Socket, "\n");
sendItems(Socket, [Color | T], Index) ->
    Msg = lists:flatten(io_lib:format("Item,~w,~s;", [Index, atom_to_list(Color)])),
    gen_tcp:send(Socket, Msg),
    sendItems(Socket, T, Index + 1).