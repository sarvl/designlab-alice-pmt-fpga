import asyncio
from dataclasses import dataclass

from pynq.overlays.base import BaseOverlay
from pynq.lib import Pmod_IO


@dataclass()
class Change:
    mode: int
    addr: int
    data: int

bo = BaseOverlay("base.bit")

clk    = Pmod_IO(bo.PMODA, 0, "out")
sdi    = Pmod_IO(bo.PMODA, 1, "out")
nsync  = Pmod_IO(bo.PMODA, 2, "out")

gains   = [0] * 16
offsets = [0] * 16
data    = [0] * 16

async def delay_ms(delay):
    await asyncio.sleep(delay / 1000)

async def spi_send(mode, addr, val):
    nsync.write(1)
    await delay_ms(1)
    nsync.write(0)

    full = (mode << 22) | (addr << 16) | (val)

    await delay_ms(1)
    for ii in range(23,-1,-1):
        sdi.write((full >> ii) & 1)
        clk.write(1)
        await delay_ms(1)
        clk.write(0)
        await delay_ms(1)
    
    await delay_ms(1)
    nsync.write(1)
    await delay_ms(1)
    nsync.write(0)

channels = [0b00000 + ii for ii in range(8)]

queue = asyncio.Queue()

async def spi_start():
    print("spi started")
    clk.write(0)
    nsync.write(1)
    while True:
        update = await queue.get()
        print(f"updating with {update.mode} {update.addr} {update.data}")
        await spi_send(update.mode, update.addr, update.data)
        await delay_ms(100)

tasks = [spi_start]

def main():
    loop = asyncio.get_event_loop()
    print(loop)
    for task in tasks:
        loop.create_task(task())

if __name__ == "__main__":
    print("starting!")
    main()

