xxlSoliderMag={}

function xxlSoliderMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self 

    self.sTb={}
    self.attTb={}
    return nc
end

function xxlSoliderMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlSoliderMag:getSTb()
    return self.sTb
end

function xxlSoliderMag:setSTb(sTb)
    self.sTb=sTb
end

function xxlSoliderMag:getAttTb()
    return self.attTb
end

function xxlSoliderMag:setAttTb(sTb)
    self.sTb=attTb
end

-- 获取当前出战士兵 isLift是否要存活的队列
function xxlSoliderMag:getStbLen(isLift)
    local len=0
    local idxTb={}
    print("isLift....",isLift)
    for k,v in pairs(self.sTb) do
        if v then
            if isLift then
                print("hp...", v.vo.hp)
                if v.vo.hp>0 then
                    len=len+1
                    table.insert(idxTb, k)
                end
            else
                len=len+1
                table.insert(idxTb, k)
            end
        end
    end
    print("lef....",len, #idxTb)
    for k,v in pairs(idxTb) do
        print(k,v)
    end
    return len,idxTb
end


-- 生成玩家
function xxlSoliderMag:makeSolider(mapSp, sceneVo, layerNum)
    self.touchRect=XXL_getRect(0, 0, G_SW, XS_cellH)
    mapSp:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    mapSp:registerScriptTouchHandler(tmpHandler,false,-(layerNum-1)*20-10,false)

    local mTb=sceneVo.soliderIdTb
    for k,v in pairs(mTb) do
        print(k,v)
        if v~=0 then
            local newVo=xxlSoliderVo:new(mapSp, k, v)
            local cell=xxlSoliderSp:new(newVo)
            local soliderSp=cell:init()
            self.sTb[k]=cell
            print("...getAtt.....", k, self.attTb[k], newVo.attNum)
            if self.attTb[newVo.colorType]==nil then
                self.attTb[newVo.colorType]=newVo.attNum
            else
                self.attTb[newVo.colorType]=math.max(self.attTb[newVo.colorType], newVo.attNum)
            end
        end
    end

    -- G_dayin(self.attTb)
    -- print("attTb........", self.attTb)
end

-- 生成玩家
function xxlSoliderMag:makeSolider_save(mapSp, sceneVo, layerNum, saveVoTb)
    self.touchRect=XXL_getRect(0, 0, G_SW, XS_cellH)
    mapSp:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    mapSp:registerScriptTouchHandler(tmpHandler,false,-(layerNum-1)*20-10,false)

    for k,v in pairs(saveVoTb) do
        if v and v~=G_Json.null then
            local newVo=xxlSoliderVo:new(mapSp, k, v.id)
            
            newVo.hp=v.hp
            newVo.lp=v.lp

            local cell=xxlSoliderSp:new(newVo)
            local soliderSp=cell:init()
            self.sTb[k]=cell
            if self.attTb[newVo.colorType]==nil then
                self.attTb[newVo.colorType]=newVo.attNum
            else
                self.attTb[newVo.colorType]=math.max(self.attTb[newVo.colorType], newVo.attNum)
            end
        end
    end
end

function xxlSoliderMag:nextChapter()
    for k,v in pairs(self.sTb) do
        v:cleanBuff()
    end
end

-- 地图事件
function xxlSoliderMag:touchEvent(fn,x,y,touch)
    if fn=="began" then
        return 1
    elseif fn=="moved" then
    elseif fn=="ended" then
        for k,v in pairs(self.sTb) do
            if v.vo.tRect:containsPoint(ccp(x,y))==true then
                v:clkHandler()
            end
        end
    else
    end
end

function xxlSoliderMag:getSoliderByType(colorType)
    for k,v in pairs(self.sTb) do
        if v.vo.colorType==colorType then
            return v
        end
    end
    return nil
end

function xxlSoliderMag:hhOver( ... )
    for k,v in pairs(self.sTb) do
        v:hhOver()
    end
end

-- 0-道具回血 1-沉默，2-dot，3-眩晕，4-破魔, 5-回血 
function xxlSoliderMag:playEff(curVo, isMonster)
    print("..s.d.f........")
    local targetNum=curVo.targetNum
    local skillType=curVo.skill
    local targetTb,tLen=self:getSkillTarget(targetNum, false, isMonster)
    if skillType==0 or skillType==5 then
        targetTb,tLen=self:getSkillTarget(targetNum, true, isMonster)
    end
    print(skillType, targetNum, "skill......", tLen)

    local function skillFun(v, curVo, tLen)
        local function skillFun2()
            local function checkFun()
                eventDispatcher:dispatchEvent("xxlAttEvet")
            end
            v:skillHandler(curVo, tLen, checkFun)
        end
        if curVo.effect==1 then
            xxlSoliderEff:ins():fsEff(curVo, v.vo, isMonster, skillFun2)
        else
            skillFun2()
        end
    end

    for k,v in pairs(targetTb) do
        print(k,v.vo.hp)
    end
    for k,v in pairs(targetTb) do
        if v then
            local skillType=curVo.skill
            local skillNum=curVo.para[targetNum]
            -- 概率释放技能
            if skillType==1 or skillType==3 then
                local randomNum=math.random(0,1)
                print("技能释放有概率，是否概率他..", randomNum<skillNum, "..targetNum...",targetNum, "..skillNum..", skillNum)
                if randomNum<skillNum then
                    skillFun(v, curVo, tLen)
                else
                    local function xxFun()
                        print("....sf.......beatt")
                        v:beAttEff(curVo, nil, true)
                    end
                    print("....sf.......att")
                    xxlSoliderEff:ins():fsEff(curVo, v.vo, isMonster, xxFun)
                end
            else
                skillFun(v, curVo, tLen)
            end
        end
    end
end

-- 获得技能释放目标
function xxlSoliderMag:getSkillTarget(targetNum, isSelf, isMonster)
    local allTb,tLen,tIdxTb
    local tSpTb={}
    if isMonster==true then
        if isSelf==true then
            tLen,tIdxTb=xxlMonsterMag:ins():getStbLen(true)
            allTb=xxlMonsterMag:ins():getMTb()
        else
            tLen,tIdxTb=xxlSoliderMag:ins():getStbLen(true)
            allTb=xxlSoliderMag:ins():getSTb()
        end
    else
        if isSelf==true then
            tLen,tIdxTb=xxlSoliderMag:ins():getStbLen(true)
            allTb=xxlSoliderMag:ins():getSTb()
        else
            tLen,tIdxTb=xxlMonsterMag:ins():getStbLen(true)
            allTb=xxlMonsterMag:ins():getMTb()
        end
    end

    if targetNum>=tLen then
        for k,v in pairs(tIdxTb) do
            table.insert(tSpTb, allTb[v])
        end
        return tSpTb,tLen
    else
        local len=targetNum
        while len>0 do
            local fidx=math.random(1, tLen)
            local rdx=tIdxTb[fidx]
            table.insert(tSpTb, allTb[rdx])
            table.remove(tIdxTb, fidx)
            len=len-1
        end
        return tSpTb,targetNum
    end

end

function xxlSoliderMag:dispose()
    for k,v in pairs(self.sTb) do
        v:dispose()
    end
    self.sTb={}
    self.attTb={}

    self.instance=nil
end