xxlMonsterMag={}

function xxlMonsterMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self 

    self.mTb={}
    return nc
end

function xxlMonsterMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlMonsterMag:getMTb()
    return self.mTb
end

function xxlMonsterMag:setMTb(mTb)
    self.mTb=mTb
end

function xxlMonsterMag:getStbLen(isLift)
    local len=0
    local idxTb={}
    for k,v in pairs(self.mTb) do
        if v then
            if isLift then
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
    return len,idxTb
end

-- 生成怪物
function xxlMonsterMag:makeMonster(mapSp, sceneVo)
    local mTb=sceneVo.monsterIdTb
    for k,v in pairs(mTb) do
        if v~=0 then
            local newVo=xxlMonsterVo:new(mapSp, k, v)
            local cell=xxlMonsterSp:new(newVo)
            local monsterSp=cell:init()
            self.mTb[k]=cell
        end
    end
end

-- 生成怪物
function xxlMonsterMag:makeMonster_save(mapSp, sceneVo, saveVoTb)
    local mTb=sceneVo.monsterIdTb
    for k,v in pairs(mTb) do
        if v~=0 then
            local newVo=xxlMonsterVo:new(mapSp, k, v)

            local hhNum=newVo.atkCD
            for m,n in pairs(saveVoTb) do
                if n and n~=G_Json.null and n.id==k then
                    if n.hp>0 then
                        newVo.hp=n.hp
                        newVo.lp=n.lp
                        hhNum=n.hhNum
                    else
                        newVo=nil
                    end
                end
            end

            if newVo then
                local cell=xxlMonsterSp:new(newVo)
                local monsterSp=cell:init()
                cell:resetData(hhNum)
                self.mTb[k]=cell
            end
        end
    end
end

-- 重制怪物
function xxlMonsterMag:resetMonster(mapSp, sceneVo)
    for k,v in pairs(self.mTb) do
        if v then
            v:dispose()
        end
    end
    self.mTb={}
    self:makeMonster(mapSp, sceneVo)
end

function xxlMonsterMag:getAttMonster(typeTb)
    local m=nil
    local m1=self.mTb[typeTb[1]]
    if m1 and m1.vo.hp>0 then
        m=m1
    elseif typeTb[2] then
        local m2=self.mTb[typeTb[2]]
        if m2 and m2.vo.hp>0 then
            m=m2
        end
    end
    return m
end

-- 每回合刷新怪物
function xxlMonsterMag:hhOver()
    for k,v in pairs(self.mTb) do
        v:hhOver()
    end
end

function xxlMonsterMag:dispose()
    for k,v in pairs(self.mTb) do
        v:dispose()
    end
    self.mTb={}

    self.instance=nil
end

-- 0-道具回血 1-沉默，2-dot，3-眩晕，4-破魔, 5-回血 
function xxlMonsterMag:playEff(vo)
    xxlSoliderMag:ins():playEff(vo, true)
end

