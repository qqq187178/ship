rewardCenterVo={}
function rewardCenterVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.flag=1--领取标记，1是可以领取，2是已经领取，3已经过期
    self.testid=0
    return nc
end

-- data：json数据，testid，测试id,没实际作用
function rewardCenterVo:initWithData(data,testid)
    if testid then
        self.testid=testid
    end

    -- 奖励的id
	if self.id == nil then
        self.id = 0
    end
    if data.id ~= nil then
        self.id = data.id
    end
    -- 奖励类型 {ac = '活动',sys = '系统',ed = '轮回','gm' = '管理工具'}
    -- sw超级武器,pw跨平台战
    -- boss海神来袭
	if self.rtype == nil then
        self.rtype = ""
    end
    if data.type ~= nil then
        self.rtype = data.type
    end
    -- 用户id
	if self.uid == nil then
        self.uid = 0
    end
    if data.uid ~= nil then
        self.uid = data.uid
    end
    -- 类型为gm时，为纯文字,直接显示，ac：表示活动id， 其他类型为英文
	if self.title == nil then
        self.title = ""
    end
    if data.title ~= nil then
        self.title = data.title
    end
    -- 领取开始时间
	if self.st == nil then
        self.st = 0
    end
    if data.st ~= nil then
        self.st = tonumber(data.st)
    end
    -- 领取过期时间
	if self.et == nil then
        self.et = 0
    end
    if data.et ~= nil then
        self.et = tonumber(data.et)
    end
    -- 描述，table 类型 内容根据type不同而变化
	if self.info == nil then
        self.info = {}
    end
    if data.info ~= nil then--不是json格式，所以需要特殊处理
        self.info = G_Json.decode(data.info)
    end
    -- 奖励列表
	if self.reward == nil then
        self.reward = {}
    end
    if data.reward ~= nil then
        self.reward = data.reward
    end
    -- r:默认代表是排行的意思，具体根据实际活动或者功能来确定
	if self.r == nil then
        self.r = 0
    end
    if self.info ~= nil and self.info.r~=nil then
        self.r = tonumber(self.info.r)
    end
    -- v:ac中代表活动版本，其他系统或者gm中，暂时不会用到
    if self.v == nil then
        self.v = 0
    end
    if self.info ~= nil and self.info.v~=nil then
        self.v = tonumber(self.info.v)
    end
    -- G_dayin(self.info)
end

function rewardCenterVo:getId()
    return self.id
end

-- 设置过期时间
function rewardCenterVo:setFlag(flag)
    self.flag=flag
end

-- 是否已经过期
function rewardCenterVo:isExpire()
    if base.serverTime>tonumber(self.et) then
        return true
    end
    return false
end

-- 活动奖励标题
function rewardCenterVo:getRewardTitleStr()
    -- cn2.lua中先不添加
    -- rewardCenterType_GM="系统奖励",
    -- rewardCenterType_SYS="系统奖励",
    local title = ""
    if self.rtype=="sys" then
        title = getlocal("rewardCenterType_SYS")
    elseif self.rtype=="gm" then
        title = self.title
    elseif self.rtype=="ac" then
        title = getlocal("activity_"..self.title.."_title")
    else
        -- 通用的标题格式：rewardcenter_self.rtype_self.title_title
        title = getlocal("rewardcenter_"..self.rtype.."_"..self.title.."_title")
    end
    return title
end

-- 获取奖励描述
function rewardCenterVo:getRewardDescStr()
    -- cn2.lua中先不添加
    -- rewardCenter_ac_common_desc="恭喜您在【{1}】中，获得了第{2}名，特发以下奖励：",
    local desc = ""
    if self.rtype=="gm" then
        if self.info.desc then
            desc = self.info.desc
        end
    elseif self.rtype=="ac" then
        -- todo   根据具体的活动，来做判断
        if self.title=="" then--如果某个活动比较特殊，可以在这里特殊处理下
        elseif self.title=="ydcz" then
            desc = getlocal("activity_"..self.title.."_rc_desc",{getlocal("month_name"..(self.info.month or 1)),(self.info.recharge or 0)})
        else
            -- 这里是走通用活动排名的
            local acName = getlocal("activity_"..self.title.."_title")
            local rank = 1
            if self.r > 0 then
                rank=self.r
                desc=getlocal("rewardCenter_ac_common_desc",{acName,rank})
            else
                desc=getlocal("activity_"..self.title.."_rc_desc")
            end
        end
    elseif self.rtype=="sky" or self.rtype=="usw" then
        desc = getlocal("rewardcenter_"..self.rtype.."_"..self.title.."_desc",{self.r})
    elseif self.rtype=="rf" then
        desc = getlocal("rewardcenter_"..self.rtype.."_"..self.title.."_desc",{self.info.lvl})  
    else
         -- 通用的描述格式：rewardcenter_self.rtype_self.title_desc
        desc = getlocal("rewardcenter_"..self.rtype.."_"..self.title.."_desc")
    end
    return desc
end

-- 奖励发放的时间描述
function rewardCenterVo:getSendRewardTimeStr()
   return  G_getDataTimeStr(self.st) 
end

-- 奖励过期的描述
function rewardCenterVo:getExpireTimeStr()
   return  G_getDataTimeStr(self.et)
end


function rewardCenterVo:getIdStr( ... )
    local arr = self.id
end




