-- 活动 神秘档案
acSmdaVoApi = {
    vo = nil,
}

function acSmdaVoApi:clearAll()
    self.vo = nil
end

-- acType代表smda_1，smda_2等等
function acSmdaVoApi:getVo(acType)
    if not self.vo then
        self.vo = activityVoApi:getActivityVo(acType)
    end
    return self.vo
end

function acSmdaVoApi:getAcVo(acType)
    return self:getVo(acType)
end

function acSmdaVoApi:getCfg(acType,key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key and cfg then
        return cfg[key]
    else
        return cfg
    end
end

function acSmdaVoApi:getVersion(acType)
    local vo = self:getVo(acType)
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acSmdaVoApi:canReward(acType)
    if acType then
        local rwdCfg = self:getCfg(acType,"rewardList")
        if rwdCfg then
            for k,v in pairs(rwdCfg) do
                if self:getRewardStatus(acType,v.index) == 1 then
                    return true
                end
            end
        end
    end
    return false
end

function acSmdaVoApi:updateSpecialData(acType,data)
    local vo = self:getVo(acType)
    if vo then
        vo:updateSpecialData(data)
    end
end

function acSmdaVoApi:isOpen(acType)
    local vo = self:getVo(acType)
    if vo and vo.st and base.serverTime >= vo.st and base.serverTime < vo.et then
        return true
    end
    return false
end

function acSmdaVoApi:isEnd(acType)
    local vo = self:getVo(acType)
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 获取活动的剩余时间
function acSmdaVoApi:getAcLeftTime(acType)
    local et = base.serverTime
    if self:getVo(acType) and self:getVo(acType).et then
        et = self:getVo().et
    end 
    return et - base.serverTime
end

-- 是否是领奖时间
function acSmdaVoApi:acIsStop(acType)
    local vo = self:getVo(acType)
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acSmdaVoApi:requestInit(callBack,aname)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(aname,sData.data[aname])
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acSmda_init(requestCallBack,aname)
end

function acSmdaVoApi:requestReward(callBack,aname,rid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(aname,sData.data[aname])
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            end
            G_dadian2("ac_"..aname.."_reward_"..rid, 1)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acSmda_reward(requestCallBack,aname,rid)
end

function acSmdaVoApi:showdScheduleSD(layerNum,acKey)
    local acType = self:getSmdaKey(acKey)
    if acType then
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSmdaScheduleSD"
            local td=acSmdaScheduleSD:new()
            local params = {layerNum = layerNum, titleStr = getlocal("activity_smda_title_v5"), smdaType=acType}
            td:init(params)
        end
        self:requestInit(showDialog,acType)
    end
end

function acSmdaVoApi:getSmdaKey(acKey)
    local cfg = smdaCfg[acKey]
    if cfg then
        for k,v in pairs(cfg) do
            local acType = "smda_"..v
            if self:getVo(acType) ~= nil then
                return acType
            end
        end
    end
end

function acSmdaVoApi:getMrthlbSelectHeroStr()
    local vo=acMrthlbVoApi:getAcVo()
    if vo and vo.selectIndex ~= 0 then
        return vo.acCfg.mainRewardList[vo.selectIndex].hero
    end
end

function acSmdaVoApi:getRewardItem(cfg)
    local heroStr = self:getMrthlbSelectHeroStr()
    if heroStr then
        local cIdx = string.find(heroStr,"_") + 1
        local heroKey = string.sub(heroStr,cIdx)
        local soulKey = heroVoApi:getSoulSid(heroKey)
        local tmp = {h={{}}}
        tmp["h"][1][soulKey] = cfg.rNum
        tmp["h"][1].index = 1
        local tb = FormatItem(tmp)
        return tb[1]
    end
end

function acSmdaVoApi:getScore(acType)
    local vo = self:getAcVo(acType)
    if vo and vo.score then
        return vo.score
    end
    return 0
end

function acSmdaVoApi:getRewardStatus(acType,index)
    local rwdCfg = self:getCfg(acType,"rewardList")[index]
    local vo = self:getAcVo(acType)
    local bRet = 0 -- 0=未完成 1=可领取 2=已领取
    if self:getScore(acType) >= rwdCfg.pointNeed then
        bRet = 1
    end
    if vo and vo.rewardFlag then
        for k,v in pairs(vo.rewardFlag) do
            if v == index then
                bRet = 2
                do break end
            end
        end
    end
    return bRet
end

function acSmdaVoApi:getSchedule(acType)
    local cur = self:getScore(acType)
    local tmp = self:getCfg(acType,"rewardList")
    local max = #tmp
    local percent = cur / max
    if cur > 0 then
        local val1, val2, val3 = 0, 0, 0
        for k,v in pairs(tmp) do
            if cur == v.pointNeed then
                return k / max
            end
            if cur > v.pointNeed then
                val3 = k
                val1 = v.pointNeed
            end
            if cur < v.pointNeed then
                val2 = v.pointNeed
                do break end
            end
        end
        if val1 > 0 and val2 > 0 and val3 > 0 then
            percent = (val3 + (cur-val1)/(val2-val1)) / max
        end
    end
    return percent
end




