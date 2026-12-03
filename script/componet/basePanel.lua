--[[
    基础容器
]]
local baseView = G_requireLua("componet/baseView")
local basePanel = class("basePanel", baseView, function()
    return CCNode:create()
end)

--
--size:容器大小 CCSizeMake(10,10)
--anchorPoint:锚点 ccp(0.5, 0.5)
--
function basePanel:ctor(size, anchorPoint)
    basePanel.super.ctor(self)

    self:registerScriptHandler(function(event) --这个版本只能收到这两个
        if event == "enter" then
            self:onEnter()
            self:onEnterLater()
        elseif event == "exit" then
            self:onExitBefore()
            self:onExit()
        end
    end)

    self:setAnchorPoint(anchorPoint or ccp(0.5, 0.5)) --设置锚点
    self:setContentSize(size or CCSizeMake(5,5) ) --设置大小
end

function basePanel:onEnterLater()
    base:addNeedRefresh(self)
end

function basePanel:onEnter()

end

function basePanel:tick()

end

function basePanel:onExitBefore()
    base:removeFromNeedRefresh(self)
end

function basePanel:onExit()

end

return basePanel