% Módulo fileManager, este módulo vai ser responsável pelas operações que envolvam documentos, seja guardar dados, ler dados etc
-module(fileManager).
-export([fileManagement/0, readFile/1, saveData/2, create/0]).

create() ->

    EmptyData = #{},
    BinaryData = term_to_binary(EmptyData),
    
    case file:write_file("gameData.txt", BinaryData) of
        ok -> 
            io:format("Arquivo 'gameData.txt' criado com sucesso.~n");
        {error, Reason} -> 
            io:format("Erro ao escrever no arquivo: ~p~n", [Reason])
    end.


fileManagement() -> 
    
    receive
        {saveData, Data, Path} ->
            saveData(Data, Path),
            fileManagement();
        {quit} -> 
            quit
    end.

readFile(Path) -> 
    
    case file:read_file(Path) of
        {ok, Bin} -> binary_to_term(Bin);
        {error, Reason} -> {error, Reason}
    end.

saveData(Data, Path) -> 
    file:write_file(Path, term_to_binary(Data)).