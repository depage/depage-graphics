RM = rm -rf
VERSION = $(shell git describe --tags --abbrev=0)

all: test doc

doc:
	cd Docs ; git clone https://github.com/depage/depage-docu.git depage-docu || true
	( cat Docs/Doxyfile ; echo "PROJECT_NUMBER=$(VERSION)" ) | doxygen -

test: vendor/bin/phpunit
	vendor/bin/phpunit --configuration Tests/PhpUnit.xml Tests/

vendor/bin/phpunit: composer.json
	composer install

clean:
	$(RM) Docs/depage-docu/ Docs/html/ vendor/ .phpunit.cache/

.PHONY: all clean test doc