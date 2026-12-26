all:
	$(MAKE) -C vis-ts-highlight
	$(MAKE) -C vis-lazygit

clean:
	$(MAKE) -C vis-ts-highlight clean
	$(MAKE) -C vis-lazygit clean

.PHONY: all clean
