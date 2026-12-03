-- socket请求队列，间隔请求，防止界面卡死
-- 注意！！！！****！！！！！ 目前只给ohos使用（3k和联运鸿蒙系统）
requestQueueVoApi={
    flag = false, -- 是否开始处理请求
    time = 1, -- 每个请求的间隔时间
    list = {}, -- 待处理队列
    tickID = nil,
    pauseTimes = nil, -- 等待请求回调读秒
}

function requestQueueVoApi:clear()
    if self.tickID ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickID)
    end
    self.flag = false
    self.time = 1
    self.list = {}
    self.tickID = nil
    self.pauseTimes = nil
end

function requestQueueVoApi:init()
    if self.tickID == nil then
        local function tickHandler()
            self:toExcute()
        end
        self.tickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tickHandler, self.time, false)
    end
end

function requestQueueVoApi:addRequest(key,func)
    local findFlag = false
    for k, v in pairs(self.list) do
        if v[1] == key then
            findFlag = true
            do break end
        end
    end

    if findFlag == false then
        table.insert(self.list,{key,func})
        self.flag = true
    end
end

function requestQueueVoApi:getOneRequest()
    local bRet = nil
    if self.list and self.list[1] then
        bRet = G_clone(self.list[1])
        table.remove(self.list,1)
    end
    return bRet
end

function requestQueueVoApi:toExcute()
    
    if self.flag ~= true then
        do return end
    end

    if self.pauseTimes ~= nil then
        self.pauseTimes = self.pauseTimes + 1
        if self.pauseTimes >= (12 / self.time) then
            self.pauseTimes = nil
        end
        do return end
    end

    local q = self:getOneRequest()

    if q == nil then
        self.flag = false
        do return end
    end

    local func = q[2]
    if func then
        local function cb()
            self.pauseTimes = nil
        end
        func(cb)
        print(" --- requestQueue excute: ",q[1])
        self.pauseTimes = 0
    end

end

