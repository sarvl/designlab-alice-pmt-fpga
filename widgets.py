import ipywidgets as widgets

input_mode = widgets.IntText(description='mode')
input_chan = widgets.IntText(description='channel')
input_data = widgets.IntText(description='data')

button = widgets.Button(description="Apply")

def apply(b):
    queue.put_nowait(Change(mode=input_mode.value, addr=input_chan.value, data=input_data.value))

button.on_click(apply)
    
widgets.VBox([input_mode, input_chan, input_data, button])
