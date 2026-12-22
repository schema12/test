local clicks = 0
function OnStart()
  print("template-started", script.object.name)
  local button = script.object:FindChild("确认按钮")
  button:AddCursorEventListener(Enum.CursorEventType.CursorClick, function()
    clicks = clicks + 1
    print("confirm-clicked", clicks)
    local title = script.object:FindChild("模板标题")
    if title then title.text = "已点击：" .. clicks end
  end)
end
