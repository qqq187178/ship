acLpbxVoApi = {}

function acLpbxVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("lpbx")
    return self.vo
end

function acLpbxVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acLpbxVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acLpbxVoApi:canReward()
    local bale = false
    if self.vo and self.vo.f and self.vo.f == 0 then
        return true
    end
    if self:isSeniorLb() then
        return true
    end
    return bale
end

function acLpbxVoApi:refreshClear()
	local vo=self:getAcVo()
	vo.lastTime=base.serverTime
	vo.f=0
end

function acLpbxVoApi:getPreRewardData()
    local temp = {}
    temp[1] = FormatItem(self.vo.acCfg.showReward1,nil,true)
    temp[2] = FormatItem(self.vo.acCfg.showReward2,nil,true)
    return temp
end


function acLpbxVoApi:showRecordSD(params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLpbxRecordSD"
    local td = acLpbxRecordSD:new()
    local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_lpbx_record_title"),
        noTouch = true,
        dataTb = {
            log = params.log,
        },
    }
    td:init(initData)
end

--是否是高级轮盘
function acLpbxVoApi:isSeniorLb()
    local able = false
    if self.vo and self.vo.big and self.vo.big > 0 then
        able = self.vo.big > 0
    end
    return able
end

function acLpbxVoApi:getDrawData()
    local temp = {}
    local cfg = self:isSeniorLb() and self.vo.acCfg.showPic2 or self.vo.acCfg.showPic1
    local bigCfg =  self:isSeniorLb() and self.vo.acCfg.showBigPic2 or self.vo.acCfg.showBigPic1
    local bd = FormatItem(bigCfg,nil,true)[1]
    for i=1,3 do
        local rd  = FormatItem(cfg,nil,true)
        local rt = self:shuffleTable(rd)    --打乱元素
        for key, value in pairs(rt) do
            if value.key == bd.key then
                table.remove(rt, key)       -- 把大奖显示在最中间
                table.insert(rt, 3, value)  -- 在目标位置插入元素
            end
        end
        temp[i] = rt
    end
    return temp
end

function acLpbxVoApi:shuffleTable(t)
    local rand = math.random 
    local iterations = #t
    local j

    for i = iterations, 2, -1 do
        j = rand(i)
        t[i], t[j] = t[j], t[i]
    end
    return t
end
