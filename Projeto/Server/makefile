MODULES = accountManager fileManager matchManager gameServer

ERLC = erlc

SRC_DIR = .

all:
	@echo "Compiling modules..."
	$(ERLC) $(addprefix $(SRC_DIR)/, $(addsuffix .erl, $(MODULES)))
	@echo "Compilation completed."

clean:
	@echo "Cleaning .beam files"
	rm -f $(SRC_DIR)/*.beam
	@echo "Done."

