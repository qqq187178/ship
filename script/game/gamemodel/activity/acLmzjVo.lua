acLmzjVo = activityVo:new()

function acLmzjVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lmzjCfg"
    self.getWayItemIdx = nil --道具获得界面，用来控制显示哪个道具的，显示道具获得界面前先设置这里
    return nc
end

function acLmzjVo:updateSpecialData(data)
    if self.a1==nil then
        self.a1=0
    end
    if self.a2==nil then
        self.a2=0
    end
    if self.a3==nil then
        self.a3=0
    end
    if self.a4==nil then
        self.a4=0
    end
    if self.gr==nil then
        self.gr={}
    end
    if data then
        if data.cfg then
            self.acCfg = lmzjCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.start then
            self.start = data.start -- 当前关卡信息
        end

        if data.a1 then
            self.a1 = data.a1 -- 刷新道具
        end

        if data.a2 then
            self.a2 = data.a2 -- 移除道具
        end

        if data.a3 then
            self.a3 = data.a3 -- 重排道具
        end

        if data.a4 then
            self.a4 = data.a4 -- 解锁关卡道具
        end

        if data.s then
            self.s = data.s --购买过的解锁位的关卡id "s1": 4 s后面是关卡的id 值是购买了几次
        end

        if data.buy then
            self.buy = data.buy --购买的道具的记录
        end

        if data.gr then
            self.gr = data.gr --进度奖励领取过标识
        end

        if data.v then
            self.chapterId = data.v -- 解锁关卡的数
        end

        if data.zgFlag then
            self.zgFlag = data.zgFlag --特权充值标志
        end

        if data.tr then
            self.tr = data.tr --任务信息
        end

        if data.task then
            self.task = data.task --任务信息
        end

        if data.b then
            self.b = data.b --关卡历史最大数据
        end

        if data.c then
            self.isPayDraw = data.c and data.c>0 --领取过特权的标志
        end
    end
end