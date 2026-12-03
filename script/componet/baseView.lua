--[[
    baseView 封装一些基础功能
]]
-- local voApiMgr = G_requireLua("manager/voApiMgr")
local baseView = class("baseView")

function baseView:ctor()
    self._eventMap = {} --事件
    self._resMap = {} --资源路径
end

--注册消息
function baseView:addEvent( eventKey, eventHandler)
    if not eventDispatcher:hasEventHandler(eventKey, eventHandler) then
        eventDispatcher:addEventListener(eventKey, eventHandler)
        self._eventMap[eventKey] = eventHandler
        -- print("添加事件 " .. eventKey)
    end
end

--移除消息
function baseView:removeEvent(eventKey)
    local eventHandler = self._eventMap[eventKey]
    if eventHandler then
        eventDispatcher:removeEventListener(eventKey, eventHandler)
        -- print("移除事件---> " .. eventKey)
    end
    self._eventMap[eventKey] = nil
end

--移除本组件所有消息
function baseView:removeAllEvent()
    for eventKey, _ in pairs(self._eventMap) do
        self:removeEvent(eventKey)
    end
    self._eventMap = {}
end

--发消息
function baseView:dispatchEvent(eventKey, data )
    eventDispatcher:dispatchEvent(eventKey, data)
end

--添加需要加载的资源路径
--plistPath资源路径
--onlyPlist是否只有plist文件
function baseView:addPlistPath(plistPath, onlyPlist)
    if plistPath and string.len(plistPath) > 0 then
        if onlyPlist then
            self._resMap[plistPath] = 2
        else 
            self._resMap[plistPath] = 1
        end
    end
end

--加载资源
function baseView:loadResource()
    G_addResource8888(function()
        if next(self._resMap) then
            for resPath, flag in pairs(self._resMap) do
                if flag == 1 then
                    spriteController:addTexture( resPath .. ".png" )
                end
                spriteController:addPlist( resPath .. ".plist" )
            end
        end
    end)
end
--卸载资源
function baseView:removeResource()
    if next(self._resMap) then
        for resPath, flag  in pairs(self._resMap) do
            if flag == 1 then
                spriteController:removeTexture( resPath .. ".png" )
            end
            spriteController:removePlist( resPath .. ".plist" )
        end
        self._resMap = {}
    end
end

--获取voApi
function baseView:getVoApi(voApiKey)
    -- return voApiMgr:getIns():getVoApi(voApiKey)
end

return baseView