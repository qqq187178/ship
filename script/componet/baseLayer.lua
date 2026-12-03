--[[
    基础Layer
]]

local baseView = G_requireLua("componet/baseView")

local baseLayer = class("baseLayer", baseView, function()
    return CCLayer:create()
end)

function baseLayer:ctor()
    baseLayer.super.ctor(self)

    self:registerScriptHandler(function(event) --这个版本只能收到这两个
        if event == "enter" then
            self:onEnter()
            self:onEnterLater()
        elseif event == "exit" then
            self:onExitBefore()
            self:onExit()
        end
    end)
end

function baseLayer:onEnterLater()
    base:addNeedRefresh(self)
end

function baseLayer:onEnter()

end

function baseLayer:tick()

end

function baseLayer:onExitBefore()
    base:removeFromNeedRefresh(self)
end

function baseLayer:onExit()

end

return baseLayer