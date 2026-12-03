acAllianceDinnerVo = activityVo:new()

function acAllianceDinnerVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/allianceDinnerCfg"
    return nc
end

function acAllianceDinnerVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = allianceDinnerCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.allianceInfo then -- 军团数据
            self:updateAllianceData(data.allianceInfo)
        end

        if data.allianceDinner then -- 个人数据
            self:updateSelfDinnerData(data.allianceDinner)
        end

    end
end

-- 军团数据
function acAllianceDinnerVo:updateAllianceData(data)
    local dinnerInfo = data.dinnerInfo
    if dinnerInfo then
        -- 宴会筹备进度
        self.prepareScheduleNum = dinnerInfo.progress or 0

        -- 宴会开启时间
        if dinnerInfo.st then
            self.openSt = dinnerInfo.st
        end

        -- 宴会结束时间
        if dinnerInfo.et then
            self.dinnerEt = dinnerInfo.et
        end

        -- 预设的宴会开启时间
        if dinnerInfo.notice and dinnerInfo.notice ~= "" then
            local timeTb = Split(dinnerInfo.notice, "-")
            self.presetTime = {tonumber(timeTb[1]), tonumber(timeTb[2])}
        end

        -- 已经设置开启时间的次数
        if dinnerInfo.setTimeNum then
            self.setTimes = dinnerInfo.setTimeNum
        end

        -- 参与宴会的成员
        if dinnerInfo.members then
            self.members = dinnerInfo.members
        end

        -- 广播列表
        if dinnerInfo.broadcast then
            -- {消息类型, 触发该条消息的玩家，获得奖励信息}
            self.noticeTb = dinnerInfo.broadcast
        end

        -- 今天是不是开过了宴会
        if dinnerInfo.startFlag then
            self.startFlag = dinnerInfo.startFlag
        end
    end

    -- 料理的请求列表
    if data.helpInfo then
        self.requirelog = data.helpInfo -- {名字, 等级, 头像, uid, fid, vip等级}
    end

    -- 请求列表当前的version
    if data.helpVersion then
        self.helpVersion = data.helpVersion
    end
end

-- 个人任务数据
function acAllianceDinnerVo:updateSelfDinnerData(data)
    -- 活动道具
    if data.item then -- 材料道具数量
        self.itemData = data.item
    end

    -- 已经做好的料理的数量
    if data.foodList then
        self.foodList = data.foodList
    end

    -- 个人料理捐献任务数据
    if data.taskRewardList then
        self.task = data.taskRewardList   -- {{当前进度 奖励领取次数 目标进度}}
    end

    -- 料理收集记录
    if data.giveOrRecRecord then
        self.record = data.giveOrRecRecord
    end

    -- 今日已经获得料理的个数
    if data.getNum then
        self.todayReceiveNum = data.getNum
    end
    
    -- 今日已经赠送料理的个数
    if data.sendNum then
        self.todayGiveNum = data.sendNum
    end

    -- 当前是不是已经请求过料理
    if data.helpFlag ~= nil then
        self.requireFlag = data.helpFlag 
    end

    -- 食材任务的数据
    if data.resTaskList then
        self.materialTaskInfo = data.resTaskList
    end
    
    -- 上次吃料理的时间
    if data.lastEatDinner then
        self.lastEatTime = data.lastEatDinner
    end

    -- 已经吃的次数
    if data.eatDinnerNum then
        self.eatTimes = data.eatDinnerNum
    end

    -- 上次碰杯时间
    if data.lastCheersCd then
        self.lastCheerTime = data.lastCheersCd
    end

    -- 是否已经入座
    if data.joinFlag then
        self.joinFlag = data.joinFlag
    end

    -- 向别人发出的碰杯请求
    if data.applyCheersList then
        self.cheerTo = data.applyCheersList[1]
    end

    -- 别人向自己发出的碰杯请求
    if data.fromCheersList then
        self.cheerNeedResponse = data.fromCheersList[1]
    end

    -- 自己已经捐的进度值
    if data.donateNums then
        self.donateNums = data.donateNums
    end
end