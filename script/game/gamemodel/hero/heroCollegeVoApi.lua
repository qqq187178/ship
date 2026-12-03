-- 将领学院
require "luascript/script/config/gameconfig/jlxyCfg"
heroCollegeVoApi={
    progress=nil,
    boxNum=nil,
    free=nil,
    buyTimes={},
    bt=0,
    drawLog={},
}

function heroCollegeVoApi:clear()
    self.progress=nil
    self.boxNum=nil
    self.free=nil
    self.buyTimes={}
    self.bt=0
    self.drawLog={}
end

function heroCollegeVoApi:formatData(data)
    if data then
        if data.jlxy then
            local jlxyData = data.jlxy
            if jlxyData.lotteryCount then -- 宝箱抽奖进度
                self.progress = jlxyData.lotteryCount
            end
    
            if jlxyData.boxNum then -- 可选奖励宝箱个数
                self.boxNum = jlxyData.boxNum
            end
    
            if jlxyData.freeNum then -- 剩余免费抽奖次数
                self.free = jlxyData.freeNum
            end
    
            if jlxyData.shopExchangeTimes then -- 商店商品购买次数
                self.buyTimes = jlxyData.shopExchangeTimes
            end
    
            if jlxyData.bt then -- 当日累计抽奖次数
                self.bt = jlxyData.bt
            end

            if jlxyData.t then -- 商店上次刷新时间
                self.lastRefreshTime = jlxyData.t
            end
        end

        if data.report then -- 抽奖记录
            self.drawLog = data.report
        end
    end

end

-- 开关状态
function heroCollegeVoApi:checkSwitchOpen()
    local openFlag = false
    local switchV = base["jlxySwitch"]
    if switchV and switchV > 0 and base.serverTime >= switchV then
        openFlag = true
    end
    return openFlag
end

-- 配置
function heroCollegeVoApi:getConfig(key)
    local cfg
    if key and jlxyCfg[key] then
        cfg = jlxyCfg[key]
    else
        cfg = jlxyCfg
    end
    return cfg
end

-- 抽奖道具信息
function heroCollegeVoApi:getDrawPropCfg()
    local cfg = self:getConfig("drawProp")
    local pInfo = FormatItem(cfg)[1]
    return cfg, pInfo
end

-- 商店道具信息
function heroCollegeVoApi:getShopPropCfg()
    local cfg = self:getConfig("shopProp")
    local pInfo = FormatItem(cfg)[1]
    return cfg, pInfo
end

-- 进度宝箱奖励配置
function heroCollegeVoApi:getBoxListCfg()
    local retTb = {}

    local boxCfg = G_clone(self:getConfig("boxList"))
    for k, v in pairs(boxCfg) do
        local addData = v
        local rInfo = FormatItem(v.r)[1]
        local sortIdx = rInfo.id

        local heroVo = heroVoApi:getHeroByHid("h"..rInfo.id)
        if heroVo then
            sortIdx = -100000+rInfo.id
        end

        addData.sortIdx=sortIdx

        table.insert(retTb, addData)
    end
    local function sortAsc(a,b)
        return a.sortIdx > b.sortIdx
    end
    table.sort(retTb,sortAsc)

    return retTb
end

-- 抽奖进度
function heroCollegeVoApi:getProgress()
    local pro = 10
    if self.progress then
        pro = self.progress
    end
    return pro
end

-- 奖励箱子个数
function heroCollegeVoApi:getBoxNum()
    local bNum = 0
    if self.boxNum then
        bNum = self.boxNum
    end
    return bNum
end

-- 剩余免费抽奖次数
function heroCollegeVoApi:getFreeDrawNum()
    local freeNum = 0
    if self.free then
        freeNum = self.free
    end
    return freeNum
end

-- 商店购买数量
function heroCollegeVoApi:getShopBuyTime()
    local buyTimes = {}
    if self.buyTimes then
        buyTimes = self.buyTimes
    end
    return buyTimes
end

-- 今日已经抽奖的累计次数
function heroCollegeVoApi:getTodayDrawTime()
    local drawTime = 0
    if self.bt then
        drawTime = self.bt
    end
    return drawTime
end

-- 抽奖记录
function heroCollegeVoApi:getDrawLog()
    local logData = {}
    if self.drawLog then
        logData = self.drawLog
    end
    return logData
end

-- 商店上次刷新时间
function heroCollegeVoApi:getLastRefreshTime()
    return self.lastRefreshTime
end

-- 商店下次刷新时间
function heroCollegeVoApi:getNextRefreshTime()
    local lastRefreshTime = self:getLastRefreshTime()
    local nextT
    if lastRefreshTime then
        nextT = lastRefreshTime + self:getConfig("circulateDay")*86400
    end
    return nextT
end

-- 重置商品购买次数
function heroCollegeVoApi:resetShopBuyNum()
    if self.buyTimes then
        for i=1, #self.buyTimes, 1 do
            self.buyTimes[i] = 0
        end
    end
end

-- 刷新接口
function heroCollegeVoApi:refreshData(callback)
    local function reqCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.hero and sData.data.hero.ainfo then
            self:formatData(sData.data.hero.ainfo)
            if callback then
                callback()
            end
        end
    end
    socketHelper:jlxy_refresh(reqCallBack)
end

-- 主界面展示
function heroCollegeVoApi:showMainDialog(layerNum, closeCallFun)
    local function realShow()
        require("luascript/script/game/scene/gamedialog/activityAndNote/acJlxyDialog")
        local td=acJlxyDialog:new(closeCallFun)
        local tabTb = {getlocal("ac_jlxy_tab1"),getlocal("ac_jlxy_tab2")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_jlxy_title"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    self:refreshData(realShow)
end