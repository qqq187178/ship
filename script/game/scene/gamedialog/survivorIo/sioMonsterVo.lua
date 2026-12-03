sioMonsterVo={}
function sioMonsterVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.nearPlayer=false --是否贴近玩家
    nc.nearDis=9999 --跟玩家的距离
    nc.isDie=false
    nc.skillCdTb = {} --被技能攻击的间隔
    nc.shootTick=0
    return nc
end

function sioMonsterVo:setNearDis(dis)
    self.nearDis=dis
end

function sioMonsterVo:getNearDis()
    return self.nearDis
end

function sioMonsterVo:initData(parent, mid, x, y, fid, rNum, isM2)
    self.fCfg=sioFightVoApi:getCfg().fList[fid]
    self.playerVo=sioFightVoApi:getPlayerVo()
    self.bulletLayer=sioFightVoApi:getBulletLayerMonster()
    self.parent=parent
    self.x=G_getInt(x)
    self.y=G_getInt(y)
    self.rNum = rNum
    self.isM2 = isM2 --是否是第二种刷新机制的怪，超过屏幕会销毁
    local cfg=sioFightVoApi:getCfg().npcList[mid]
    self.cfg = cfg
    self.scale=cfg.size
    self.model=cfg.model
    local lvCfg = sioFightVoApi:getChapterVo():getChapterCfg()
    self.hp=cfg.baseHp * self.fCfg.eHpRate * lvCfg.eHpRate --敌人基础血量
    self.dmg=cfg.baseDmg * self.fCfg.eDmgRate * lvCfg.eDmgRate --敌人基础伤害
    self.speed=cfg.npcSpeed --移动速度
    self.bulletId=cfg.bulletId --子弹id
    self.shootTime=cfg.shootTime --射击子弹的时间间隔
    self.bulletSpeed=cfg.speed --子弹移动速度（像素/秒）
    self.energy=cfg.energy --被击杀获得能量值
    self.skillIdTb=cfg.skillId or {} --技能
    self.rPool=cfg.rpool or {} --掉落池
    self.score=cfg.score
    self.npcState=cfg.npcState
    self.type = cfg.type
    self.quality = cfg.quality
    self.curHp=self.hp
    self.removeDis =sioFightVoApi:getCfg().delRange
    self.mSp=G_addSp(parent, ccp(x, y), "m"..self.model.."_a0.png", {anchorCcp = ccp(0.5, 0.5), childNum = 999999})

    local hpLayer = sioFightVoApi:getBloodLayer()
    self.hpBkgSp=G_addSp(hpLayer, ccp(self.x, self.y+G_getH(self.mSp)*0.5), "zjdmx_fight_monster_proBkg"..self.type..".png", {anchorCcp=ccp(0.5,0.5), childNum=0})
    self.hpSp=G_addSp(self.hpBkgSp, ccp(1,1), "zjdmx_fight_monster_pro"..self.type..".png", {anchorCcp=ccp(0,0)})

    -- AddProgramTimer(self.mSp, ccp(G_getW(self.mSp)/2, G_getH(self.mSp)), 74751, 11, "", "zjdmx_fight_monster_proBkg"..self.type..".png", "zjdmx_fight_monster_pro"..self.type..".png", 11,nil,nil,nil,nil,18,nil,5)
    -- local ccprogress = self.mSp:getChildByTag(74751)
    -- ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    -- ccprogress:setPercentage(100)
    -- self.hpSp = ccprogress
    -- self.mSp:setScale(self.scale)
    self:setSp(self.mSp)
    self.isDie=false

    if sioFightVoApi:getIsYouHua()==false then
        if self.cfg.model==14 or self.cfg.model==15 or self.cfg.model==16 then
            picName = "zjdmx_fight_waterBoss"
            self.shSp=G_addOneEff(self.mSp, G_getC(self.mSp), 10, "zjdmx_fight_waterBoss", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1})
        else
            self.wbkg=G_addSp(self.mSp, G_getC(self.mSp), "zjdmx_fight_water0.png", {anchorCcp=ccp(0.5,0.5), opacity=0, childNum=-1})
            self.wbkg:setScaleY(0.8)
            self.shSp=G_addOneEff(self.wbkg, ccp(G_getW(self.wbkg)*0.5, G_getH(self.wbkg)*0.5-20), 10, "zjdmx_fight_water", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, scale=G_getH(self.mSp)/150})
        end
    end


    self.mSp:initWithSpriteFrameName(self:getPicByImgId())

    local skillCfgList = sioFightVoApi:getCfg().skillList
    self.skillVoTb = {}
    for k,v in pairs(self.skillIdTb) do
        local sVo
        local sCfg = skillCfgList[v]
        if sCfg.sType==900 then
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill900Vo"
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill900BulletVo"
            sVo = sioSkill900Vo:new(self.bulletLayer, self.playerVo, self)
        elseif sCfg.sType==901 then
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill901Vo"
            sVo = sioSkill901Vo:new(self.playerVo, self)
        elseif sCfg.sType==902 then
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill902Vo"
            sVo = sioSkill902Vo:new(self.playerVo, self)
        elseif sCfg.sType==903 then
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill903Vo"
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill903BulletVo"
            sVo = sioSkill903Vo:new(self.bulletLayer, self.playerVo, self)
        elseif sCfg.sType==904 then
            require "luascript/script/game/scene/gamedialog/survivorIo/sioSkill904Vo"
            sVo = sioSkill904Vo:new(self.playerVo, self)
        end
        if sVo then
            sVo:init(sCfg)
            table.insert(self.skillVoTb, sVo)
        end
    end
end


function sioMonsterVo:die()
    if sioFightVoApi:getIsYouHua()==false then
        G_addOneEff(self.parent, ccp(self.x, self.y), 8, "zjdmx_monster_die_boom", {blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=self.type==3 and 1.2 or 1})
    end

    self:drop(self.fCfg.rPool)
    for k,v in pairs(self.rPool) do
        self:drop(v)
    end

    local chapterVo=sioFightVoApi:getChapterVo()
    if chapterVo and chapterVo.addKillNum then
        chapterVo:addKillNum(1)
        chapterVo:addScoreNum(self.score)
    end
    self:dispose()
end

function sioMonsterVo:drop(rid)
    local poolCfg=sioFightVoApi:getCfg().pool[rid]
    if poolCfg==nil then
        do return end
    end
    local randomNum=math.random()
    if randomNum>poolCfg.rng then
        do return end
    end

    if self.type>1 then
        local skillTb = sioSelectSkillVoApi:getSelectBossSkillList()
        if skillTb==nil or #skillTb<1 then
            return
        end
    end

    if poolCfg.pool then
        local randomNum=math.random()
        local poolsCfg = sioFightVoApi:getCfg().pools[poolCfg.pool]
        for k,v in pairs(poolsCfg) do
            randomNum = randomNum - v[2]
            if randomNum<=0 then
                local item=FormatItem(v[1])[1]
                if item.type=="zjdmx" and item.key=="n4" then
                    if item.num>0.5 then
                        item.pic="zjdmx_item_n4b.png"
                    else
                        item.pic="zjdmx_item_n4a.png"
                    end
                end
                sioFightPool:getDropVo(self.x+math.random(1,100), self.y+math.random(1,100), item)
                return
            end
        end
    else
        local item=FormatItem(poolCfg.rpool)[1]
       if item.type=="zjdmx" and item.key=="n1" then
            if poolCfg.icon==1 then
                item.pic="zjdmx_item_n1a.png"
            else
                item.pic="zjdmx_item_n1b.png"
            end
        end
        sioFightPool:getDropVo(self.x, self.y, item, poolCfg.scale)
    end
    
end

-- 保存坐标
function sioMonsterVo:setPos(x,y)
    self.x=G_getInt(x)
    self.y=G_getInt(y)
    self.mSp:setPosition(x,y)
    if self.hpBkgSp then
        self.hpBkgSp:setPosition(self.x, self.y+self.r)
    end
    -- if self.wbkg then
    --     self.wbkg:setPosition(self.x, self.y+self.r)
    -- end
    -- if self.hpSp then
    --     self.hpSp:setPosition(x,y-self.r-6)
    -- else
    --     self.parent:reorderChild(self.mSp, 999999-self.y-self.r)
    -- end
    if self.isM2 then
        local mx,my = self.x,self.y

        local moveLayer = sioFightVoApi:getMoveLayer()
        local layerX,layerY=G_getPx(moveLayer),G_getPy(moveLayer)
        local lx = 0-layerX
        local rx = lx+G_SW
        local by = 0-layerY
        local ty = by+G_SH
        local bNum = self.r+self.removeDis --100为边界值，超过屏幕外100像素再销毁

        -- 左右边界碰撞
        if (mx + bNum < lx) or (mx - bNum > rx) or (my + bNum < by) or (my - bNum > ty) then
            self:dispose()
        end
    end

    -- if self.testSp then
    --     self.testSp:setPosition(self.x, self.y)
    --     self.testCSp:setPosition(self.x, self.y)
    -- end
    -- self:updateTest()
end

-- 只修改坐标，先不更新显示
function sioMonsterVo:setPos2(x,y, playerPosTb)
    self.x=G_getInt(x)
    self.y=G_getInt(y)
    self.rNum = G_getAngleByPos(ccp(x,y), playerPosTb)
    self.mSp:initWithSpriteFrameName(self:getPicByImgId())
end

-- 设置
function sioMonsterVo:setSp(mSp)
    self.mSp=mSp
    self.x=G_getPx(mSp)
    self.y=G_getPy(mSp)
    self.r=G_getW(mSp)*0.5*self.scale
    self.w=self.r
    self.h=G_getH(mSp)*0.5*self.scale

    -- -- test ===========
    -- for k,v in pairs(self.testTb or {}) do
    --     v:setPosition(self.x, self.y)
    -- end
    -- if self.testSp==nil then
    --     self.testSp = G_addSp(self.parent, ccp(self.x, self.y), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=20, opacity=50})
    --     self.testSp:setScale((self.r*2)/100)
    -- end
    -- if self.testCSp==nil then
    --     self.testCSp=G_addSp(self.parent, ccp(self.x, self.y), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=9999999, scale=0.1})
    -- end
end

-- 获取坐标
function sioMonsterVo:getPos()
    return self.x, self.y
end

function sioMonsterVo:att(dt)
    -- 当fasttick用，计算怪物被玩家攻击的cd间隔
    for k,v in pairs(self.skillCdTb) do
        self.skillCdTb[k] = v-dt
    end

    for k,v in pairs(self.skillVoTb) do
        v:fastTick(dt, mVo)
    end
end

function sioMonsterVo:beAtt(addHp)
    if self.isDie==true then
        do return end
    end
    local playerVo = sioFightVoApi:getPlayerVo()
    local addHp, isBJ = playerVo:getInfoByFight(playerVo.RATE_GET_CRITICAL, addHp)
    self:flyBlood(-addHp, isBJ and 2 or 1)
    self.curHp=self.curHp-addHp
    if self.hpSp then
        self.hpSp:setScaleX(self.curHp/self.hp)
    end
    if self.curHp<=0 then
        self:die()
    end
end

function sioMonsterVo:canBeAttSkill(skillId)
    return self.skillCdTb[skillId]==nil or self.skillCdTb[skillId]<=0
end

function sioMonsterVo:beAttSkill(addHp, skillId, lineCd)
    self.skillCdTb[skillId] = lineCd
    self:beAtt(addHp)
end

function sioMonsterVo:flyBlood(bloodNum, type)
    bloodNum=math.abs(math.ceil(bloodNum))
    sioBloodVoApi:flyBlood(self.x, self.y+self.r, bloodNum, type)
end

-- 销毁
function sioMonsterVo:dispose()
    self.isDie = true

    -- if self.testSp then
    --     self.testSp:removeFromParentAndCleanup(true)
    --     self.testSp=nil
    -- end
    -- if self.testCSp then
    --     self.testCSp:removeFromParentAndCleanup(true)
    --     self.testCSp=nil
    -- end

    if self.hpBkgSp then
        self.hpBkgSp:removeFromParentAndCleanup(true)
        self.hpBkgSp=nil
    end

    if self.wbkg then
        self.wbkg:removeFromParentAndCleanup(true)
        self.wbkg=nil
    end
    if self.mSp then
        self.mSp:stopAllActions()
        self.mSp:removeFromParentAndCleanup(true)
        self.mSp=nil
    end

    if self.skill902Spa then
        self.skill902Spa:removeFromParentAndCleanup(true)
        self.skill902Spa = nil
    end
    self=nil
end

function sioMonsterVo:getPicByImgId()
    local r = self.rNum
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local tr=45--间隔多少度
    local midR=tr*0.5 
    local rNum=self:getRid(r)
    if self.skill901Sp then
        self.skill901Sp:setRotation(-self.rNum+90)
        self.skill901Sp:setPosition(self.x, self.y)
    end
    if self.skill902Spa then
        if self.skill902Spa.mzOver==nil then
            self.skill902Spa:setRotation(-self.rNum+90)
        end
        self.skill902Spa:setPosition(self.x, self.y)
    end
    local shipPic="m"..self.model.."_a"..rNum..".png"
    self:changeShSp(rNum)
    self:changeSkill901Sp(rNum)
    -- self:updateTest()
    return shipPic
end

function sioMonsterVo:changeSkill901Sp(rNum)
    -- 如果改这里，看sioFightScene最上面注释
    if self.skillEff901 then
        local sp = self.skillEff901
        if self.cfg.model==14 then
            local spH = 177
            if rNum==3 then
                sp:setPosition(118,spH-103)
                sp:setScaleX(0.75)
                sp:setScaleY(1.2)
                sp:setRotation(240)
            elseif rNum==4 then
                sp:setPosition(90,spH-88)
                sp:setScaleX(0.75)
                sp:setScaleY(1.2)
                sp:setRotation(270)
            elseif rNum==5 then
                sp:setPosition(119,spH-72)
                sp:setScaleX(0.8)
                sp:setScaleY(1.2)
                sp:setRotation(295)
            elseif rNum==6 then
                sp:setPosition(150,spH-76)
                sp:setScaleX(0.9)
                sp:setScaleY(1)
                sp:setRotation(0)
            elseif rNum==7 then
                sp:setPosition(195,spH-70)
                sp:setScaleX(0.7)
                sp:setScaleY(1)
                sp:setRotation(60)
            elseif rNum==0 then
                sp:setPosition(216,spH-90)
                sp:setScaleX(0.75)
                sp:setScaleY(1.2)
                sp:setRotation(90)
            elseif rNum==1 then
                sp:setPosition(186,spH-102)
                sp:setScaleX(0.75)
                sp:setScaleY(1.2)
                sp:setRotation(120)
            elseif rNum==2 then
                sp:setPosition(153,spH-101)
                sp:setScaleX(0.9)
                sp:setScaleY(1)
                sp:setRotation(180)
            end
        elseif self.cfg.model==15 then
            local spH = 155
            if rNum==3 then
                sp:setPosition(106,spH-88)
                sp:setScaleX(0.6)
                sp:setScaleY(1.2)
                sp:setRotation(240)
            elseif rNum==4 then
                sp:setPosition(86,spH-82)
                sp:setScaleX(0.6)
                sp:setScaleY(1.2)
                sp:setRotation(270)
            elseif rNum==5 then
                sp:setPosition(110,spH-65)
                sp:setScaleX(0.65)
                sp:setScaleY(1.1)
                sp:setRotation(295)
            elseif rNum==6 then
                sp:setPosition(135,spH-73)
                sp:setScaleX(0.8)
                sp:setScaleY(0.9)
                sp:setRotation(0)
            elseif rNum==7 then
                sp:setPosition(168,spH-65)
                sp:setScaleX(0.6)
                sp:setScaleY(1)
                sp:setRotation(60)
            elseif rNum==0 then
                sp:setPosition(185,spH-84)
                sp:setScaleX(0.6)
                sp:setScaleY(1.2)
                sp:setRotation(90)
            elseif rNum==1 then
                sp:setPosition(171,spH-95)
                sp:setScaleX(0.65)
                sp:setScaleY(1.1)
                sp:setRotation(120)
            elseif rNum==2 then
                sp:setPosition(132,spH-92)
                sp:setScaleX(0.75)
                sp:setScaleY(0.9)
                sp:setRotation(180)
            end
        elseif self.cfg.model==16 then
            local spH = 178
            if rNum==3 then
                sp:setPosition(110,spH-95)
                sp:setScaleX(0.65)
                sp:setScaleY(1.2)
                sp:setRotation(240)
            elseif rNum==4 then
                sp:setPosition(86,spH-82)
                sp:setScaleX(0.6)
                sp:setScaleY(1.2)
                sp:setRotation(270)
            elseif rNum==5 then
                sp:setPosition(110,spH-70)
                sp:setScaleX(0.65)
                sp:setScaleY(1.1)
                sp:setRotation(295)
            elseif rNum==6 then
                sp:setPosition(140,spH-73)
                sp:setScaleX(0.8)
                sp:setScaleY(0.9)
                sp:setRotation(0)
            elseif rNum==7 then
                sp:setPosition(180,spH-67)
                sp:setScaleX(0.6)
                sp:setScaleY(1)
                sp:setRotation(60)
            elseif rNum==0 then
                sp:setPosition(190,spH-80)
                sp:setScaleX(0.6)
                sp:setScaleY(1.2)
                sp:setRotation(90)
            elseif rNum==1 then
                sp:setPosition(170,spH-95)
                sp:setScaleX(0.65)
                sp:setScaleY(1.1)
                sp:setRotation(120)
            elseif rNum==2 then
                sp:setPosition(140,spH-92)
                sp:setScaleX(0.75)
                sp:setScaleY(0.9)
                sp:setRotation(180)
            end
        end
    end
end

function sioMonsterVo:changeShSp(rNum)
    -- 如果改这里，看sioFightScene最上面注释
    if self.shSp then
        if self.cfg.model==14 then
            local spH = 177
            if rNum==3 then
                self.shSp:setPosition(167,spH-83)
                self.shSp:setScaleX(0.35)
                self.shSp:setScaleY(0.88)
                self.shSp:setRotation(245)
            elseif rNum==4 then
                self.shSp:setPosition(164,spH-90)
                self.shSp:setScaleX(0.3)
                self.shSp:setScaleY(1)
                self.shSp:setRotation(270)
            elseif rNum==5 then
                self.shSp:setPosition(165,spH-94)
                self.shSp:setScaleX(0.3)
                self.shSp:setScaleY(0.85)
                self.shSp:setRotation(295)
            elseif rNum==6 then
                self.shSp:setPosition(152,spH-97)
                self.shSp:setScaleX(0.38)
                self.shSp:setScaleY(0.58)
                self.shSp:setRotation(0)
            elseif rNum==7 then
                self.shSp:setPosition(146,spH-91)
                self.shSp:setScaleX(0.33)
                self.shSp:setScaleY(0.83)
                self.shSp:setRotation(250)
            elseif rNum==0 then
                self.shSp:setPosition(143,spH-91)
                self.shSp:setScaleX(0.28)
                self.shSp:setScaleY(1)
                self.shSp:setRotation(90)
            elseif rNum==1 then
                self.shSp:setPosition(137,spH-88)
                self.shSp:setScaleX(0.33)
                self.shSp:setScaleY(0.87)
                self.shSp:setRotation(115)
            elseif rNum==2 then
                self.shSp:setPosition(150,spH-70)
                self.shSp:setScaleX(0.38)
                self.shSp:setScaleY(0.65)
                self.shSp:setRotation(180)
            end
        elseif self.cfg.model==15 then
            local spH = 155
            if rNum==3 then
                self.shSp:setPosition(142,spH-79)
                self.shSp:setScaleX(0.28)
                self.shSp:setScaleY(0.78)
                self.shSp:setRotation(245)
            elseif rNum==4 then
                self.shSp:setPosition(144,spH-84)
                self.shSp:setScaleX(0.21)
                self.shSp:setScaleY(0.92)
                self.shSp:setRotation(270)
            elseif rNum==5 then
                self.shSp:setPosition(145,spH-85)
                self.shSp:setScaleX(0.26)
                self.shSp:setScaleY(0.75)
                self.shSp:setRotation(295)
            elseif rNum==6 then
                self.shSp:setPosition(135,spH-86)
                self.shSp:setScaleX(0.3)
                self.shSp:setScaleY(0.48)
                self.shSp:setRotation(0)
            elseif rNum==7 then
                self.shSp:setPosition(132,spH-82)
                self.shSp:setScaleX(0.25)
                self.shSp:setScaleY(0.75)
                self.shSp:setRotation(245)
            elseif rNum==0 then
                self.shSp:setPosition(130,spH-83)
                self.shSp:setScaleX(0.2)
                self.shSp:setScaleY(0.9)
                self.shSp:setRotation(90)
            elseif rNum==1 then
                self.shSp:setPosition(130,spH-78)
                self.shSp:setScaleX(0.25)
                self.shSp:setScaleY(0.78)
                self.shSp:setRotation(115)
            elseif rNum==2 then
                self.shSp:setPosition(138,spH-75)
                self.shSp:setScaleX(0.3)
                self.shSp:setScaleY(0.55)
                self.shSp:setRotation(180)
            end
        elseif self.cfg.model==16 then
            local spH = 178
            if rNum==3 then
                self.shSp:setPosition(168,spH-82)
                self.shSp:setScaleX(0.28)
                self.shSp:setScaleY(0.73)
                self.shSp:setRotation(245)
            elseif rNum==4 then
                self.shSp:setPosition(173,spH-100)
                self.shSp:setScaleX(0.2)
                self.shSp:setScaleY(0.8)
                self.shSp:setRotation(270)
            elseif rNum==5 then
                self.shSp:setPosition(158,spH-110)
                self.shSp:setScaleX(0.24)
                self.shSp:setScaleY(0.64)
                self.shSp:setRotation(295)
            elseif rNum==6 then
                self.shSp:setPosition(140,spH-105)
                self.shSp:setScaleX(0.3)
                self.shSp:setScaleY(0.45)
                self.shSp:setRotation(0)
            elseif rNum==7 then
                self.shSp:setPosition(129,spH-96)
                self.shSp:setScaleX(0.25)
                self.shSp:setScaleY(0.65)
                self.shSp:setRotation(245)
            elseif rNum==0 then
                self.shSp:setPosition(116,spH-98)
                self.shSp:setScaleX(0.2)
                self.shSp:setScaleY(0.73)
                self.shSp:setRotation(90)
            elseif rNum==1 then
                self.shSp:setPosition(121,spH-82)
                self.shSp:setScaleX(0.25)
                self.shSp:setScaleY(0.65)
                self.shSp:setRotation(115)
            elseif rNum==2 then
                self.shSp:setPosition(139,spH-80)
                self.shSp:setScaleX(0.32)
                self.shSp:setScaleY(0.5)
                self.shSp:setRotation(180)
            end
        else
            local sr=45
            local rTb={0, sr*1, sr*2, sr*3, sr*4, sr*5, sr*6, sr*7}
            self.shSp:setRotation(rTb[rNum+1])
        end
    end
end

function sioMonsterVo:getHitRectCfg()
    local ncCfg = sioFightVoApi:getCfg().npcColList[self.cfg.model]
    local r = self.rNum
    r=r==0 and 0 or math.floor(-1*r)
    if r<0 then
        r=360+r
    end
    local tr=45--间隔多少度
    local midR=tr*0.5 
    local rNum=self:getRid(r)+1
    local cfg = ncCfg[rNum]
    return cfg
end

-- function sioMonsterVo:updateTest()
--     if self.cfg.model==14 or self.cfg.model==15 or self.cfg.model==16 then
--     else
--         return
--     end
--     -- test ============
--     self.ox = self.ox or 0
--     self.oy = self.oy or 0
--     if self.ox==self.x and self.oy==self.y then
--         return
--     end
--     self.ox = self.x
--     self.oy = self.y
--     for k,v in pairs(self.testTb or {}) do
--         v:removeFromParentAndCleanup(true)
--         v = nil
--     end
--     self.testTb = {}
--     local cfg = self:getHitRectCfg()
--     if cfg.t==1 then
--         local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
--         local sw = cfg.s[1][1]
--         local sh = cfg.s[1][2]
--         sx = sx-sw*0.5
--         sy = sy-sh*0.5
--         local testSp = G_addSp(self.parent, ccp(sx, sy), "zjdmx_rect.png", {anchorCcp = ccp(0, 0), childNum=9999999, opacity=250})
--         testSp:setScaleX(sw/100)
--         testSp:setScaleY(sh/100)
--         table.insert(self.testTb, testSp)
--     else
--         local cTb = {}
--         for k,v in pairs(cfg.c) do
--             local sx,sy = self:getTruePos(v[1], v[2])
--             local r = cfg.s[k][1]*0.5
--             local testSp = G_addSp(self.parent, ccp(sx, sy), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=9999999, opacity=250})
--             testSp:setScale((r*2)/100)
--             table.insert(self.testTb, testSp)
--         end
--     end
--     if self.testCSp==nil then
--         self.testCSp=G_addSp(self.parent, ccp(self.x, self.y), "test_circle.png", {anchorCcp = ccp(0.5, 0.5), childNum=9999999, scale=0.1})
--     end
-- end

function sioMonsterVo:getRid(r)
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

function sioMonsterVo:hasSkill901(dt, px, py, nearDis)
    if self.time_s901 and self.time_s901>0 then
        -- 冲锋速度speed 偏转间隔dta 偏转角度限制dti
        local dta = self.skillCfg901.dta
        local dti = self.skillCfg901.dti
        -- 偏转检测间隔
        if self.dtaTime==nil or self.dtaTime<0 then
            self.dtaTime = dta
            local newRNum = G_getAngleByPos(ccp(self.x,self.y), ccp(px, py))
            local oldRNum = self.oldRNum or newRNum

            newRNum = self:normalizeAngle(newRNum)
            oldRNum = self:normalizeAngle(oldRNum)
            -- 计算角度差值
            local angleDiff = self:angleDifference(oldRNum, newRNum)
            -- 应用角度限制
            local limitedDiff = 0
            if math.abs(angleDiff) > dti then
                limitedDiff = (angleDiff > 0) and dti or -dti
            else
                limitedDiff = angleDiff
            end
            -- 更新追逐者角度
            local getRNum = self:normalizeAngle(oldRNum + limitedDiff)
            local sx, sy, ax, ay = G_moveXY2(self.x, self.y, getRNum, self.skillCfg901.speed*dt)
            self.x=G_getInt(sx)
            self.y=G_getInt(sy)
            -- self:setPos2(sx, sy, ccp(px, py))
            self.ax_skill901 = ax/dt
            self.ay_skill901 = ay/dt
            self.oldRNum = getRNum
        else
            self.dtaTime = self.dtaTime - dt or 0
            -- local sx, sy, ax, ay = G_moveXY2(self.x, self.y, self.oldRNum, self.skillCfg901.speed*dt)
            self.x=G_getInt(self.x+self.ax_skill901*dt)
            self.y=G_getInt(self.y+self.ay_skill901*dt)
            -- self:setPos2(self.x+self.ax_skill901, self.y+self.ay_skill901, ccp(px, py))  
        end
        self.rNum = self.oldRNum
        self.mSp:initWithSpriteFrameName(self:getPicByImgId())
        local sx,sy,nearPlayer,curDis=G_moveXY3(self.x, self.y, px, py, self.skillCfg901.speed*dt, nearDis)
        self.nearPlayer=nearPlayer
        self:setNearDis(curDis)

        self.time_s901 = self.time_s901 - dt
        if nearPlayer==true then
            self.time_s901 = 0
            self.playerVo:beAtt(self.dmg*self.skillCfg901.damage)
        end
        return true
    else
        self.oldRNum = self.rNum
        if self.skillEff901 then
            self.skillEff901:removeFromParentAndCleanup(true)
            self.skillEff901 = nil
        end
        return false 
    end
end

-- 角度标准化到0-360范围
function sioMonsterVo:normalizeAngle(angle)
    while angle < 0 do
        angle = angle + 360
    end
    while angle >= 360 do
        angle = angle - 360
    end
    return angle
end

-- 计算角度差值（考虑360度环绕）
function sioMonsterVo:angleDifference(current, target)
    local diff = target - current
    if diff > 180 then
        diff = diff - 360
    elseif diff < -180 then
        diff = diff + 360
    end
    return diff
end

function sioMonsterVo:skill901(skillCfg)
    self.skillCfg901 = skillCfg
    local playTb = {1,2,3,4,5,6,7,8,9,10}
    self.skill901Sp = G_addOneEff(self.bulletLayer, ccp(self.x, self.y), #playTb, "zjdmx_skill_s901a_", {isOne=true, playTb=playTb, anchorCcp=ccp(0.5,0),blendInfo={GL_SRC_ALPHA,GL_ONE}, callBack=function()
        self.skill901Sp:removeFromParentAndCleanup(true)
        self.skill901Sp = nil
        self.cfgSkill901 = self.skillCfg901
        self.time_s901 = self.skillCfg901.sustainTime

        if self.mSp then
            self.skillEff901=G_addOneEff(self.mSp, G_getC(self.mSp), 10, "zjdmx_skill_s901b_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5), delay=0.1, chilNum=10})
        end
    end})
    self.skill901Sp:setRotation(-self.rNum+90)
end

function sioMonsterVo:skill902(skillCfg)
    self.skill902Spa = G_addSp(self.parent, ccp(self.x, self.y), "zjdmx_skill_s902.png", {anchorCcp = ccp(0.5, 0), childNum=999999})
    self.skill902Spa:setScaleX(0.2)
    self.skill902Spa:setScaleY(0.25)
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    self.skill902Spa:setBlendFunc(blendFunc)

    local function showLineFun()
        local rNum = self.rNum
        if self.isDie==true or self.mSp==nil then
            self.skill902Spa = nil
            return
        end
        
        self.skill902Spa.mzOver=true
        self.skill902Spa:setScale(1)

        E_dealyFun(self.mSp, 1, function()
            self.skill902Spa:removeFromParentAndCleanup(true)
            self.skill902Spa = nil

            if self.isDie==true or self.mSp==nil then
                return
            end
            local lineW = 730
            local lineH = 24
            local tx,ty = G_moveXY2(self.x, self.y, rNum, lineW)
            local linePosTb = G_calculateParallelLines(self.x,self.y,tx,ty, lineH)
            -- 判断和怪物的碰撞
            local isHit = self.playerVo:checkBeHit_line(linePosTb[1][1], linePosTb[1][2], linePosTb[1][3], linePosTb[1][4])
            if isHit==false then
                isHit = self.playerVo:checkBeHit_line(linePosTb[2][1], linePosTb[2][2], linePosTb[2][3], linePosTb[2][4])
                -- isHit = G_segment_circle_intersection(linePosTb[2][1], linePosTb[2][2], linePosTb[2][3], linePosTb[2][4], self.playerVo.x, self.playerVo.y, self.playerVo.r)
            end
            if isHit==true then
                self.playerVo:beAtt(self.dmg*skillCfg.damage, 902)
            end
            local skill902Spb = G_addOneEff(self.mSp, ccp(self.r, self.r-80), 12, "zjdmx_skill_s902a_", {isOne=true, anchorCcp=ccp(1-690/730,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, delay = 0.033})
            skill902Spb:setRotation(-rNum)
            local skill902Spc = G_addOneEff(self.mSp, ccp(self.r, self.r-80), 12, "zjdmx_skill_s902b_", {isOne=true, anchorCcp=ccp(1-690/730,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, delay = 0.033})
            skill902Spc:setRotation(-rNum)
        end)
    end

    local scaleTo1 =  CCScaleTo:create(0.1, 0.4, 1)
    local scaleTo2 =  CCScaleTo:create(0.2, 0.8, 1)
    local scaleTo3 =  CCScaleTo:create(0.2, 0.4, 1)
    local scaleTo4 =  CCScaleTo:create(0.2, 0.8, 1)
    local scaleTo5 =  CCScaleTo:create(0.2, 0.4, 1)
    local scaleTo6 =  CCScaleTo:create(0.2, 0.8, 1)
    local delay = CCDelayTime:create(0.3)
    local callFunc=CCCallFunc:create(showLineFun)
    local acArr=CCArray:create()
    acArr:addObject(scaleTo1)
    acArr:addObject(scaleTo2)
    acArr:addObject(scaleTo3)
    acArr:addObject(scaleTo4)
    acArr:addObject(scaleTo5)
    acArr:addObject(scaleTo6)
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.skill902Spa:runAction(seq)
    self.skill902Spa:setRotation(-self.rNum+90)
end

function sioMonsterVo:checkBeAttRect(bx, by, br)
    if self.cfg.model==14 or self.cfg.model==15 or self.cfg.model==16 then
        return self:checkBeHit(bx, by, br)
    else
        -- return G_getDistance3(self.x, self.y, bx, by, br+self.r)
        return G_circleHit(self.x, self.y, bx, by, br, self.r)
    end
end

-- 检测是否碰撞线段
function sioMonsterVo:checkBeHit_line(lx1, ly1, lx2, ly2)
    local cfg = self:getHitRectCfg()
    if cfg.t==1 then
        local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
        local w = cfg.s[1][1]
        local h = cfg.s[1][2]
        sx = sx-w*0.5
        sy = sy-h*0.5

        local line0={x1=lx1, y1=ly1, x2=lx2, y2=ly2}
        local line1={x1=sx, y1=sy, x2=sx+w, y2=sy}
        local line2={x1=sx, y1=sy, x2=sx, y2=sy+h}
        local line3={x1=sx+w, y1=sy+h, x2=sx+w, y2=sy}
        local line4={x1=sx+w, y1=sy+h, x2=sx, y2=sy+h}
        local isHit = false
        if G_linesIntersect(line0, line1)==true then
            return true
        end
        if G_linesIntersect(line0, line2)==true then
            return true
        end
        if G_linesIntersect(line0, line3)==true then
            return true
        end
        if G_linesIntersect(line0, line4)==true then
            return true
        end
    else
        local cTb = {}
        for k,v in pairs(cfg.c) do
            local sx,sy = self:getTruePos(v[1], v[2])
            local r = cfg.s[k][1]*0.5
            if G_segment_circle_intersection(lx1, ly1, lx2, ly2, sx, sy, r)==true then
                return true
            end
        end
    end
    return false
end

function sioMonsterVo:getTruePos(rx, ry)
    local sx = self.x - self.w
    sx = sx + rx

    local sy = self.y
    sy = sy + (self.h - ry)

    return sx, sy
end

-- 检测是否碰撞
function sioMonsterVo:checkBeHit(mx, my, mr)
    local cfg = self:getHitRectCfg()
    if cfg.t==1 then
        local sx,sy = self:getTruePos(cfg.c[1][1], cfg.c[1][2])
        local sw = cfg.s[1][1]
        local sh = cfg.s[1][2]
        sx = sx-sw*0.5
        sy = sy-sh*0.5
        return G_circleRectCollision({x=sx, y=sy, width=sw, height=sh}, {x=mx, y=my, radius=mr})
    else
        local cTb = {}
        for k,v in pairs(cfg.c) do
            local sx,sy = self:getTruePos(v[1], v[2])
            local r = cfg.s[k][1]*0.5
            if G_circleHit_easy(mx, my, sx, sy, mr, r)==true then
                return true
            end
        end
    end
    return false
end