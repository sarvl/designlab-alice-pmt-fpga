hit1  = Pmod_IO(bo.PMODB, 0, "out")
hit2  = Pmod_IO(bo.PMODB, 1, "out")

hit1.write(0)
hit2.write(0)
hit1.write(1)
hit2.write(1)
hit1.write(0)
hit2.write(0)
