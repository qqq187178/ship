acLoggingPlayerVo = {}

function acLoggingPlayerVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.effLen = 16 --特效帧数
    self.effSpeed = 0.1 --特效播放间隔
    return nc
end

function acLoggingPlayerVo:init(parent, sx, sy, carryNum)
    local vo = acLoggingVoApi:getAcVo()
    self.parent = parent
    self.maxWoodNum = acLoggingVoApi:getCfg2().gNum
    self.rNum = 0 --出生角度
    self.carryNum = vo.cy[2] or 0 --身上树的数量
    self.rIdx = self:getRidx(self.rNum) --播放哪个方向的特效
    self.effIdx = 1 --播放第几帧的特效
    self.dtNum = 0 --fastTick的时间
    self.isMoving = false
    self.carryType = 0 -- 0未搬运状态 1原木 2木材
    if vo.cy[1]=="p2" or vo.cy[1]=="p4" then
        self.carryType=1
    elseif vo.cy[1]=="p3" then
        self.carryType=2
    end
    self.woodSpTb = {}
    self.playEffing = false

    self.pNode=G_addSp(parent, ccp(sx, sy), "BlackAlphaBg.png", {anchorCcp=ccp(0,0), childNum=9999-math.ceil(sy), opacity=0, scale=1.2})
    self.peopleSp=G_addSp(self.pNode, ccp(0, 0), self:getCurImgStr(), {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.handSp=G_addSp(self.pNode, ccp(0, 0), "acLogging_mainClose.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.spr = math.max(G_getW(self.peopleSp)*0.3, G_getH(self.peopleSp)*0.3)
    self.handSp:setVisible(false)
    self.woodNode = CCNode:create()
    self.pNode:addChild(self.woodNode)
    for i=1,self.maxWoodNum do
        local woodSp=G_addSp(self.woodNode, ccp(0, (i-1)*5), "acLogging_mainClose.png", {anchorCcp=ccp(0.5,0.5), childNum=i})
        woodSp:setVisible(false)
        self.woodSpTb[i] = woodSp
    end
    self:refreshOther()

    -- test
    -- local sp=G_addSp(self.pNode, ccp(0, -self.spr), "acLogging_handler2.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    -- sp:setScale(self.spr*2/G_getW(sp))

end

function acLoggingPlayerVo:getRidx(r)
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local tr=45--间隔多少度
    local midR=tr*0.5 
    local rIdx=self:getRid(r)
    return rIdx
end

function acLoggingPlayerVo:getRid(r)
    local tr=45--间隔多少度
    local midr=tr*0.5 
    if r>tr*8-midr or r<=tr*1-midr then
        return 0 --337.5-22.5
    elseif r>tr*1-midr and r<=tr*2-midr then
        return 1 --22.5-67.5
    elseif r>tr*2-midr and r<=tr*3-midr then
        return 2
    elseif r>tr*3-midr and r<=tr*4-midr then
        return 3
    elseif r>tr*4-midr and r<=tr*5-midr then
        return 4
    elseif r>tr*5-midr and r<=tr*6-midr then
        return 5
    elseif r>tr*6-midr and r<=tr*7-midr then
        return 6
    elseif r>tr*7-midr and r<=tr*8-midr then
        return 7
    end
end

function acLoggingPlayerVo:getPlayerPos()
    return G_getPx(self.pNode), G_getPy(self.pNode)
end

function acLoggingPlayerVo:getPlayerWH()
    return G_getW(self.peopleSp), G_getH(self.peopleSp)
end

function acLoggingPlayerVo:dispose()
    if self.pNode then
        self.pNode:removeFromParentAndCleanup(true)
        self.pNode=nil
    end
end

function acLoggingPlayerVo:setPosition(tx, ty)
    self.pNode:setPosition(tx,ty)
    self.parent:reorderChild(self.pNode,9999-math.ceil(G_getPy(self.pNode)))
end

function acLoggingPlayerVo:fastTick(dt)
    if self.isMoving then
        self.dtNum = self.dtNum + dt
        if self.dtNum<self.effSpeed then
            return
        end
        self.dtNum=self.dtNum-self.effSpeed
    
        self.effIdx=self.effIdx+1
        if self.effIdx>self.effLen then
            self.effIdx=1
        end
        self.peopleSp:initWithSpriteFrameName(self:getCurImgStr())
        self:refreshOther()
    end
end

function acLoggingPlayerVo:startRun()
    self.isMoving = true
end

function acLoggingPlayerVo:stopRun()
    self.isMoving = false
    self.effIdx = 1
    local picStr = self:getCurImgStr()
    self.peopleSp:initWithSpriteFrameName(picStr)
end

function acLoggingPlayerVo:setRotation(rNum)
    self.rIdx=self:getRidx(rNum)
end

function acLoggingPlayerVo:refreshOther()
    if self.carryType==0 or self.carryNum<1 then
        self.handSp:setVisible(false)
        self:hideWood()
        return
    end
    local picStr = self.carryType==1 and "logging_ba" or "logging_bb"
    local treeNode = nil
    local treePic = picStr..self.rIdx.."_"..self.effIdx..".png"
    self.handSp:setVisible(false)
    if self.rIdx==1 then
        self.pNode:reorderChild(self.peopleSp, 1)
        self.pNode:reorderChild(self.woodNode, 3)
    elseif self.rIdx==2 then
        self.pNode:reorderChild(self.peopleSp, 1)
        self.pNode:reorderChild(self.woodNode, 3)
    elseif self.rIdx==3 then
        self.pNode:reorderChild(self.peopleSp, 1)
        self.pNode:reorderChild(self.woodNode, 3)
    elseif self.rIdx==4 then
        self.pNode:reorderChild(self.peopleSp, 1)
        self.pNode:reorderChild(self.woodNode, 3)
    elseif self.rIdx==5 then
        self.handSp:setVisible(true)
        self.handSp:initWithSpriteFrameName("logging_bhand"..self.rIdx.."_"..self.effIdx..".png")
        self.pNode:reorderChild(self.peopleSp, 2)
        self.pNode:reorderChild(self.handSp, 3)
        self.pNode:reorderChild(self.woodNode, 1)
    elseif self.rIdx==6 then
        self.handSp:setVisible(true)
        self.handSp:initWithSpriteFrameName("logging_bhand"..self.rIdx.."_"..self.effIdx..".png")
        self.pNode:reorderChild(self.peopleSp, 2)
        self.pNode:reorderChild(self.handSp, 3)
        self.pNode:reorderChild(self.woodNode, 1)
    elseif self.rIdx==7 then
        self.handSp:setVisible(true)
        self.handSp:initWithSpriteFrameName("logging_bhand"..self.rIdx.."_"..self.effIdx..".png")
        self.pNode:reorderChild(self.peopleSp, 2)
        self.pNode:reorderChild(self.handSp, 3)
        self.pNode:reorderChild(self.woodNode, 1)
    elseif self.rIdx==8 then
        self.pNode:reorderChild(self.peopleSp, 3)
        self.pNode:reorderChild(self.woodNode, 1)
    end

    self:refreshWoodSp(treePic)
end

function acLoggingPlayerVo:startCarry(buildId, mapVo)
    if self.playEffing==true then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    local carryType = 0
    local carryNum = 0
    if buildId==5 and self.carryType~=2 then
        carryType = 1
        carryNum = math.min(self.maxWoodNum - self.carryNum, vo.p2)
    elseif buildId==6 and self.carryType~=2 then
        carryType = 1
        carryNum = math.min(self.maxWoodNum - self.carryNum, vo.p4)
    elseif buildId==7 and self.carryType~=1 then
        carryType = 2
        carryNum = math.min(self.maxWoodNum - self.carryNum, vo.p3)
    else
        return
    end
    if carryNum<1 then
        return
    end
    self.mapVo = mapVo
    self.parentDialog = mapVo.parentDialog
    self.parentDialog:showWait()
    self.playEffing = true

    self.carryType = carryType
    -- self.carryNum = carryNum
    self.isMoving=false
    self.effIdx = 1
    local picStr = self:getCurImgStr()
    self.peopleSp:initWithSpriteFrameName(picStr)
    self:refreshOther()

    for i=1,carryNum do
        self:flyWoodEff(buildId, true, carryNum, i, self.carryNum+i)
    end
end

function acLoggingPlayerVo:stopCarry(buildId, mapVo)
    if self.playEffing==true then
        return
    end
    local vo = acLoggingVoApi:getAcVo()
    self.mapVo = mapVo
    self.parentDialog = mapVo.parentDialog
    self.parentDialog:showWait()
    self.playEffing = true
    self.isMoving=false
    self.effIdx = 1
    local picStr = self:getCurImgStr()
    self.peopleSp:initWithSpriteFrameName(picStr)
    self:refreshOther()

    local oldCarryNum = self.carryNum
    for i=1,self.carryNum do
        self:flyWoodEff(buildId, false, oldCarryNum, i, self.carryNum-i+1 - 25)
    end
end

function acLoggingPlayerVo:flyWoodEff(buildId, flyToPeople, carryNum, playIdx, woodIdx)
    local allBuildCfg = acLoggingVoApi:getCfg2().allBuilds
    local cfg = acLoggingVoApi:getCfg2()
    local sx,sy
    local tx,ty = G_getPx(self.pNode),G_getPy(self.pNode)+60+woodIdx*6
    local effNumFun = nil
    local buildVo
    local pid = nil
    if buildId==5 then
        local bCfg = allBuildCfg[3]
        sx,sy = bCfg.px, bCfg.py
        buildVo = self.mapVo.buildVoTb[3]
        effNumFun = function()
            local vo = acLoggingVoApi:getAcVo()
            vo.p2 = vo.p2 - 1
            buildVo:refreshPro()
        end
        pid = "p2"
    elseif buildId==6 then
        local bCfg = allBuildCfg[4]
        sx,sy = bCfg.px, bCfg.py
        buildVo = self.mapVo.buildVoTb[4]
        effNumFun = function()
            local vo = acLoggingVoApi:getAcVo()
            vo.p4 = vo.p4 - 1
            buildVo:refreshPro()
        end
        pid = "p4"
    elseif buildId==7 then
        local bCfg = allBuildCfg[2]
        buildVo = self.mapVo.buildVoTb[2]
        if flyToPeople==true then
            sx,sy = bCfg.px, bCfg.py
            effNumFun = function()
                local vo = acLoggingVoApi:getAcVo()
                vo.p3 = vo.p3 - 1
                buildVo:refreshPro()
            end
            pid = "p3"
        else
            sx,sy = tx,ty
            tx,ty = bCfg.px, bCfg.py
            effNumFun = function()
                local vo = acLoggingVoApi:getAcVo()
                if vo.lg[1]==0 then
                    vo.lg[2] = base.serverTime
                end
                vo.lg[1] = vo.lg[1]+1
                buildVo:refreshPro()
            end
        end
    elseif buildId==8 then
        local bCfg = allBuildCfg[1]
        buildVo = self.mapVo.buildVoTb[8]
        sx,sy = tx,ty
        tx,ty = bCfg.px, bCfg.py
        effNumFun = function()
            local vo = acLoggingVoApi:getAcVo()
            local cfg = acLoggingVoApi:getCfg2()
            vo.bk[3] = vo.bk[3] + 1
            local blv = vo.bk[1] + 1
            if blv>#cfg.bucketList then
            else
                local needNum = cfg.bucketList[blv].u - (vo.bk[3] or 0)
                if needNum==0 then
                    vo.bk[1] = vo.bk[1] + 1
                    vo.bk[3] = 0
                    
                    self.mapVo.buildVoTb[1]:levelUp()
                end
                buildVo:refreshPro()
            end
        end
    end
    sy = sy + 120
    local effSp = G_addOneEff(self.parent, ccp(sx, sy), 9, "logging_woodEff"..(self.carryType==1 and "a" or "b"), {delay = 0.01, childNum=10, anchorCcp=ccp(0.5,0.5), isblend=false})
    effSp:setVisible(false)
    local acArr = CCArray:create()
    acArr:addObject(CCDelayTime:create(playIdx * 0.1))
    acArr:addObject(CCCallFunc:create(function (...)
        effSp:setVisible(true)
        effNumFun()
    end))
    acArr:addObject(CCEaseSineInOut:create(CCMoveTo:create(0.1, ccp(tx,ty))))
    acArr:addObject(CCCallFunc:create(function (...)
        effSp:stopAllActions()
        effSp:removeFromParentAndCleanup(true)
        effSp = nil
        if flyToPeople==true then
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fmhd then
                    acLoggingVoApi:updateData(sData.data.fmhd)
                    self.parentDialog:hideWait()
                    self.playEffing = false
                    buildVo:refreshPro()
                end
            end
            self.carryNum =  self.carryNum + 1
            if playIdx==carryNum then
                socketHelper:fmhd_carry(pid, carryNum, requestCallBack)
            end
        else
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fmhd then
                    acLoggingVoApi:updateData(sData.data.fmhd)
                    self.carryType = 0
                    self.parentDialog:hideWait()
                    self.playEffing = false
                    buildVo:refreshPro()
                    self.peopleSp:initWithSpriteFrameName(self:getCurImgStr())
                end
            end
            self.carryNum =  self.carryNum - 1
            if self.carryNum==0 then
                if buildId==7 and self.carryType==1 then
                    socketHelper:fmhd_conver(requestCallBack)
                elseif buildId==8 and self.carryType==2 then
                    socketHelper:fmhd_addwood(requestCallBack)
                end
            end
        end
        self:refreshOther()
    end))
    local seq = CCSequence:create(acArr)
    effSp:runAction(seq)
end

function acLoggingPlayerVo:hideWood()
    for i=1,self.maxWoodNum do
        self.woodSpTb[i]:setVisible(false)
    end
end

function acLoggingPlayerVo:refreshWoodSp(treePic)
    local carryNum = self.carryNum
    for i=1,self.maxWoodNum do
        if i<=carryNum then
            self.woodSpTb[i]:setVisible(true)
            self.woodSpTb[i]:initWithSpriteFrameName(treePic)
        else
            self.woodSpTb[i]:setVisible(false)
        end
    end
end

function acLoggingPlayerVo:getCurImgStr()
    if self.carryType==0 then
        return "logging_a"..self.rIdx.."_"..self.effIdx..".png"
    else
        return "logging_b"..self.rIdx.."_"..self.effIdx..".png"
    end
end

