xxlMag={}

function xxlMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self 

    nc.shipTb=nil
    nc.itemTb={0,0,0}
    nc.hlayer=0--历史最高层
    nc.troops={}--已解锁的船
    nc.btimes=0--今日购买挑战次数
    nc.curChapter=0--今日最高层
    nc.day_at=0--每日重置时间戳
    nc.fhNum=0--已经复活次数
    nc.ljGameNum=0
    nc.ljChapterNum=0
    nc.cjTb={0,0,0}
    nc.fightOver=false--是否显示着战斗结果界面
    return nc
end

function xxlMag:updateData(data)
    if data.hlayer then
        self.hlayer=data.hlayer--历史最高层
    end
    if data.troops then
        self.troops=data.troops--已解锁的船
    end

    if data.btimes then
        self.btimes=data.btimes--今日购买挑战次数
    end
    if data.tlayer then
        self.curChapter=data.tlayer--今日最高层
    end
    if data.day_at then
        self.day_at=data.day_at--每日重置时间戳
    end
    if data.props then
        self.itemTb=data.props--携带道具
    end
    if data.playnum then
        self.ljGameNum=data.playnum--累计玩了多少次
    end
    if data.succnum then
        self.ljChapterNum=data.succnum--累计玩了多少关
    end
    if data.achieve then
        self.cjTb=data.achieve--成就数据
    end
    if data.rnum then
        self.rnum=data.rnum--领取奖励数量
    end
end

function xxlMag:isFree()
    local isToday=G_isToday(self.day_at)
    return not isToday
end

function xxlMag:getTroops()
    return self.troops
end

function xxlMag:getBtimes()
    return self.btimes
end

function xxlMag:getDay_at()
    return self.day_at
end

function xxlMag:getCurChapter()
    return self.curChapter
end

function xxlMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlMag:getShipTb()
    local cacheStr=G_getCache("xxl_fight_shipTb")
    if cacheStr and cacheStr~="" then
        self.shipTb=G_Json.decode(cacheStr)
    else
        self.shipTb={1,2,3,4,5}
    end
    return self.shipTb
end

function xxlMag:setShipTb(shipTb)
    self.shipTb=shipTb
end

function xxlMag:getItemTb()
    return self.itemTb
end

function xxlMag:setItemTb(itemTb)
    self.itemTb=itemTb
end

function xxlMag:dispose()
    if xxlCellEff then
        xxlCellEff:ins():dispose()
    end
    if xxlMonsterEff then
        xxlMonsterEff:ins():dispose()
    end
    if xxlSoliderEff then
        xxlSoliderEff:ins():dispose()
    end

    self.shipTb=nil
    self.itemTb={0,0,0}
    self.hlayer=0--历史最高层
    self.troops={}--已解锁的船
    self.btimes=0--今日购买挑战次数
    self.curChapter=0--今日最高层
    self.day_at=0--每日重置时间戳
    self.fhNum=0--已经复活次数
    self.ljGameNum=0
    self.ljChapterNum=0
    self.cjTb={0,0,0}
    self.fightOver=false--是否显示着战斗结果界面
end