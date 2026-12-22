%Módulo accountManager, será responsável pela gestão dos dados das contas dos utilizadores
-module(accountManager).
-export([accountsManagement/1, register/4, deleteAccount/4, login/4, logout/3]).

% Uma conta é representada por {UserName => {Password, Nível, Sequencia (de vitórias ou derrotas), Maior Sequencia de Vitórias, EstadoOnline}}

accountsManagement(Accounts) -> 

    FileName = "gameData.txt",

    receive
        {register, From, UName, PWord} ->
            NewAccounts = register(Accounts, From, UName, PWord),
            accountsManagement(NewAccounts);
        {delete_account, From, UName, PWord} ->
            NewAccounts = deleteAccount(Accounts, From, UName, PWord),
            accountsManagement(NewAccounts);
        {login, From, UName, PWord} -> 
            NewAccounts = login(Accounts, From, UName, PWord),
            accountsManagement(NewAccounts);
        {logout, From, UName} ->
            NewAccounts = logout(Accounts, From, UName),
            accountsManagement(NewAccounts);
        {get_user_level, From, UName} -> 
            Level = getUserLevel(Accounts, UName),
            From ! {Level, account_manager},
            accountsManagement(Accounts);
        {top10, From} ->
            List = getTop10(Accounts),
            From ! {List, account_manager},
            accountsManagement(Accounts);
        {update_streak, UName, Update} -> 
            NewAccounts = updateStreak(Accounts, UName, Update),
            accountsManagement(NewAccounts);
        saveData ->
            file_manager ! {saveData, Accounts, FileName}, 
            accountsManagement(Accounts);
        {ended, From} -> 
            From ! {ended, account_manager}

    end.


register(Accounts, From, UName, PWord) -> 

    case maps:find(UName, Accounts) of

        {ok, _} -> 
            From ! {account_exists, account_manager},
            NewAccounts = Accounts;
        _ -> 
            NewAccounts = maps:put(UName, {PWord, 1, 0, 0, 0, true}, Accounts),
            From ! {account_created, account_manager}
    end,
    NewAccounts.

% TODO: Talvez seja preciso acrescentar aqui um caso em que o user é encontrado mas a password está errada, ainda não sei se vai dar para associar o User atual
deleteAccount(Accounts, From, UName, PWord) -> 

    case maps:find(UName, Accounts) of 

        {ok, {PWord,_,_,_,_,_}} -> 
            NewAccounts = maps:remove(UName, Accounts),
            From ! {account_deleted, account_manager};
        _ -> 
            From ! {wrong_password, account_manager},
            NewAccounts = Accounts
    end,
    NewAccounts.

login(Accounts, From, UName, PWord) ->

    case maps:find(UName, Accounts) of 

        {ok, {PWord, Lv, LvProgress, Strk, BstStrk, false}} -> 
            NewAccounts = maps:update(UName, {PWord, Lv, LvProgress, Strk, BstStrk, true}, Accounts),
            From ! {successfull_login, account_manager};
        {ok, {PWord, _, _, _, _, true}} ->
            From ! {already_online, account_manager},
            NewAccounts = Accounts;
        {ok, _} ->
            From ! {wrong_password, account_manager},
            NewAccounts = Accounts;
        _ ->
            From ! {account_notFound, account_manager},
            NewAccounts = Accounts
    end,
    NewAccounts.

logout(Accounts, From, UName) ->

    case maps:find(UName, Accounts) of

        {ok, {PWord, Lv, LvProgress, Strk, BstStrk, true}} -> 
            NewAccounts = maps:update(UName, {PWord, Lv, LvProgress, Strk, BstStrk, false}, Accounts),
            From ! {successfull_logout, account_manager};
        % TODO: Talvez não seja preciso este offline nem o accountNotFound, à partida o utilizador já está logado e online
        {ok, _} ->
            From ! {already_offline, account_manager},
            NewAccounts = Accounts;
        _ ->
            From ! {account_notFound, account_manager},
            NewAccounts = Accounts
    end,
    NewAccounts.

getUserLevel(Accounts, UName) -> 

    {ok, {_, Lv, _, _, _, _}} = maps:find(UName, Accounts),
    Lv.

getTop10(Accounts) -> 

    List = maps:to_list(Accounts),
    Sorted = lists:sort(
        fun({_, {_, Lv1, _, _, _, _}}, {_, {_, Lv2, _, _, _, _}}) ->
            Lv2 =< Lv1
        end,
        List
    ),

    Sorted2 = lists:sort(
        fun({_, {_, _, _, Strk1, _, _}}, {_, {_, _, _, _, Strk2, _}}) ->
            Strk2 =< Strk1
        end,
        Sorted
    ),

    lists:sublist(Sorted2, 10).

updateStreak(Accounts, UName, UpdateResult) -> 
    {P, Lv, LvProgress, Strk, BStrk, Stat} = maps:get(UName, Accounts),
    if UpdateResult == 1 ->
        NewStrk = Strk + 1,

        if NewStrk > BStrk -> 
            NewBStrk = NewStrk;

            true -> 
                NewBStrk = BStrk
        end;

        true -> 
            NewStrk = 0,
            NewBStrk = BStrk

    end,

    {NewLv, NewLvProgress} = getNewLevel(Lv, LvProgress, UpdateResult),

    maps:put(UName,{P, NewLv, NewLvProgress, NewStrk, NewBStrk, Stat}, Accounts).

getNewLevel(Lv, LvProgress, UpdateResult) ->
    case UpdateResult of
        1 ->                                % Ganhou a partida
            case LvProgress of
                LP when LP < 0 ->           % Estava numa sequencia de derrotas
                    {Lv, 1};  
                LP ->
                    case LP + 1 of
                        NewLP when NewLP == Lv ->   % Subiu de Nível
                            {Lv + 1, 0};
                        NewLP ->                    % Não subiu de Nível
                            {Lv, NewLP}
                    end
            end;

        0 ->                                % Pedreu a partida
            Limit = (Lv + 1) div 2,
            case LvProgress of
                LP when LP > 0 ->           % Estava numa sequencia de vitórias
                    {Lv, -1};  
                LP ->   
                    case LP - 1 of          
                        NewLP when NewLP < -Limit andalso Lv > 1 ->     % Desceu de Nivel
                            {Lv - 1, 0}; 
                        NewLP ->                                        % Não desceu de Nível
                            {Lv, NewLP} 
                    end
            end
    end.