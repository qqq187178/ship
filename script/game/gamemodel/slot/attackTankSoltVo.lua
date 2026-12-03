attackTankSoltVo={
}

function attackTankSoltVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- slotId:队列ID troops:坦克部队  isGather:队列状态  st:开始进攻时间 dist:航行结束时间
--param heatLv: 富矿热度等级
--targetid,troops,level,type,isGather,st,dist,maxRes,res,gts,ges,bs,tName,isHelp,vate,heatLv
function attackTankSoltVo:initData(slotId,data)

     self.slotId=slotId
     self.targetid=data.targetid
     self.troops=data.troops
     self.isGather=tonumber(data.isGather) --是否采集资源（打玩家为false）
     self.level=data.level
     self.type=data.type
     self.st=data.st
     self.dist=data.dist
     self.maxRes=data.maxRes
     self.res=data.res
     self.gts=data.gts
     self.ges=data.ges
     self.bs=data.bs
     self.tName=data.tName
     self.signState=0 --标记显示用
     self.isHelp=data.isHelp
     self.vate = data.vate
     self.heatLv=tonumber(data.heatLv) or 0
     self.goldMine=data.goldMine--{?,变成金矿的时间,金矿等级}
     self.gts1=data.gts1--作为金矿的采集的初始时间
     if data.gems==nil then--gems 该金矿采集的金币
        self.gems=0
     else
        self.gems=tonumber(data.gems) or 0
     end
     self.endPosition=nil --终点像素坐标
     self.rebelIndex=data.rebelForce
     self.heroTrialColor = data.color

     self.mType = data.mType
     self.speed = data.speed
     self.seaWarFlag = data.seaWarFlag
     self.allianceName = data.tAname
     self.ylbdFlag = data.ylbdFlag -- 是不是银龙部队
     self.ylbd = data.ylbd -- 银龙部队召唤者的uid
     self.mid = data.mid -- 世界地图坐标唯一id

     if data.grade then--入侵军难度等级
        self.grade = tonumber(data.grade)
     else
        self.grade = 0
     end

    if data.allianceGather then -- 军团集结队伍标识 返航的队列不算军团集结
        self.allianceGather = data.allianceGather
    end
    if data.captainPos then -- 军团集结 队长基地坐标
        self.captainPos = data.captainPos
    end
    if data.gatheret then -- 军团集结 大队伍出发时间
        self.gatheret = data.gatheret
    end
    if data.aid then -- 军团集结 军团id
        self.aid = data.aid
    end
    if data.u then -- 集结队列里面的队员id
        self.aGatherUid = data.u
    end
    if data.personal then -- 个人单独攻打火焰岛
        self.personal = data.personal
    end
    if data.et6  then -- 军团集结的出发倒计时
        self.gatherGoTime = data.et6
    end
    if data.cauid then -- 军团集结的出发倒计时
        self.gatherTeamId = data.cauid
    end
    if data.yuid then
        self.gatherYlcId = data.yuid
    end
    if data.ybtzuid then
        self.gatherYbtzId = data.ybtzuid
    end
    -- 军团集结 队长的队伍出发了，则把出征倒计时的e6清空
    if self.dist and self.et6 and (self.isGather == 7 or self.isGather == 13) then
        self.et6 = nil
    end
    -- 军团集结 队长的队伍返回，则把dist清空
    if self.bs and self.dist and (self.isGather == 7 or self.isGather == 13) then
        self.dist = nil
    end
    -- 军团集结 队员从队长家返回时，按普通的返回队列处理
    if self.bs and (self.isGather == 8 or self.isGather == 12) then
        self.isGather = 0
    end
    -- 军团集结 队长的队伍出发了，则把出征倒计时的e6清空 ylc
    if self.dist and self.et6 and self.isGather == 10 then
        self.et6 = nil
    end
    -- 军团集结 队长的队伍返回，则把dist清空 ylc
    if self.bs and self.dist and self.isGather == 10 then
        self.dist = nil
    end
    -- 军团集结 队员从队长家返回时，按普通的返回队列处理 ylc
    if self.bs and self.isGather == 11 then
        self.isGather = 0
    end

    if data.skin then
        self.skin = data.skin
    end

    self.msid = data.msid
end

function attackTankSoltVo:setStartPoint(point)
    self.startPosition = point
end

function attackTankSoltVo:getStartPoint()
    return self.startPosition
end

function attackTankSoltVo:setEndPoint(point)
    self.endPosition = point
end

function attackTankSoltVo:getEndPoint()
    return self.endPosition
end

-- 采集已经完成
function attackTankSoltVo:resIsOver()
    self.isGather = 3
end