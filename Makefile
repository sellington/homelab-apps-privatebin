.PHONY: deploy stop status

deploy:
	nomad job run privatebin.nomad

stop:
	nomad job stop -purge $(basename privatebin.nomad .nomad)

status:
	nomad job status $(basename privatebin.nomad .nomad)
