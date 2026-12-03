
sioFightVoApi = {
    acCfg = require "luascript/script/config/gameconfig/zjdmxBtCfg",
    mVoList = nil,
    playerVo = nil,
    fightScene=nil,
    skillDialogWaitNum={0,0,0}, --等待显示的选择技能界面和boss技能界面数量
    skillDialogIsShow=false,
    isYouHua = false --是否启用优化模式
}

function sioFightVoApi:dispose()
    self.monsterBVoTb = {}
end

function sioFightVoApi:getPro(proNum)
    local num=proNum*0.75
    num=num+13
    -- print(proNum, num)
    return num
end

function sioFightVoApi:getIsYouHua()
    return self.isYouHua
end

function sioFightVoApi:setIsYouHua(isYouHua)
    self.isYouHua = isYouHua
end

-- 找到距离某点最近的怪 shootRTb扇形区域内搜索
function sioFightVoApi:getNearMonster(shootR,shootDis)
    local mVo=nil
    for k,v in pairs(self.mVoList) do
        local inShoot=math.abs(v.rotationNum2-self.playerVo.rotationNum)<shootR
        
        if inShoot==true then
            if mVo==nil or v.nearDis<mVo.nearDis then
                mVo=v
            end
        end
    end
    -- if mVo and mVo.nearDis<=shootDis then
        return mVo
    -- end
end

-- 寻找范围内距离最近的目标
function sioFightVoApi:getNearMonster2(shootDis)
    local mVo=nil
    for k,v in pairs(self.mVoList) do
        if (mVo==nil and v.nearDis<shootDis) or (mVo and v.nearDis<mVo.nearDis) then
            mVo=v
        end
    end
    return mVo
end

-- 寻找屏幕内随机目标
function sioFightVoApi:getNearMonsterSceen(shootDis)
    local mapScale = self.moveLayer:getScale() 
    local layerX,layerY=G_getPx(self.moveLayer)/mapScale, G_getPy(self.moveLayer)/mapScale
    local lx = 0-layerX
    local rx = lx+G_SW/mapScale
    local by = 0-layerY
    local ty = by+G_SH/mapScale

    local allNearTb = {}
    for k,v in pairs(self.mVoList) do
        if v.x>lx and v.x<rx and v.y>by and v.y<ty then
            table.insert(allNearTb, v)
        end
    end
    local findNum = #allNearTb
    return findNum>0 and allNearTb[math.random(1,findNum)] or nil
end

-- 寻找范围内随机目标
function sioFightVoApi:getNearMonster3(shootDis)
    local allNearTb = {}
    for k,v in pairs(self.mVoList) do
        if v.nearDis<shootDis then
            table.insert(allNearTb, v)
        end
    end
    local findNum = #allNearTb
    return findNum>0 and allNearTb[math.random(1,findNum)] or nil
end

-- 搜索爆炸范围内的怪
function sioFightVoApi:getBoomMonster(x,y,r)
    local mVoTb={}
    for k,v in pairs(self.mVoList) do
        if G_getDistance3(x, y, v.x, v.y, v.r+r)==true then
            table.insert(mVoTb, v)
        end
    end
    return mVoTb
end

function sioFightVoApi:getCfg()
    return self.acCfg
end

function sioFightVoApi:setMVoList(mVoList)
    self.mVoList=mVoList
end

function sioFightVoApi:getMVoList()
    return self.mVoList
end

function sioFightVoApi:setPlayerVo(playerVo)
    self.playerVo=playerVo
end

function sioFightVoApi:getPlayerVo()
    return self.playerVo
end

function sioFightVoApi:setMapVo(mapVo)
    self.mapVo=mapVo
end

function sioFightVoApi:getMapVo()
    return self.mapVo
end

function sioFightVoApi:setChapterVo(chapterVo)
    self.chapterVo=chapterVo
end

function sioFightVoApi:getChapterVo()
    return self.chapterVo
end

function sioFightVoApi:setFgithVo(fightVo)
    self.fightVo=fightVo
end

function sioFightVoApi:getFgithVo()
    return self.fightVo
end

function sioFightVoApi:setFightScene(fightScene)
    self.fightScene=fightScene
end

function sioFightVoApi:getFightScene()
    return self.fightScene
end

function sioFightVoApi:getMapScale()
    return self.moveLayer:getScale()
end

function sioFightVoApi:setMoveLayer(moveLayer)
    self.moveLayer=moveLayer
end

function sioFightVoApi:getMoveLayer()
    return self.moveLayer
end

function sioFightVoApi:setMonsterLayer(monsterLayer)
    self.monsterLayer=monsterLayer
end

function sioFightVoApi:getMonsterLayer()
    return self.monsterLayer
end

function sioFightVoApi:setMonsterLayer2(monsterLayer2)
    self.monsterLayer2=monsterLayer2
end

function sioFightVoApi:getMonsterLayer2()
    return self.monsterLayer2
end

function sioFightVoApi:setBloodLayer(bloodLayer)
    self.bloodLayer=bloodLayer
end

function sioFightVoApi:getBloodLayer()
    return self.bloodLayer
end

function sioFightVoApi:setBulletLayer(bulletLayer)
    self.bulletLayer=bulletLayer
end

function sioFightVoApi:getBulletLayer()
    return self.bulletLayer
end

function sioFightVoApi:setBulletLayerMonster(bulletLayerMonster)
    self.bulletLayerMonster=bulletLayerMonster
end

function sioFightVoApi:getBulletLayerMonster()
    return self.bulletLayerMonster
end

function sioFightVoApi:setMapScene(mapScene)
    self.mapScene=mapScene
end

function sioFightVoApi:getMapScene()
    return self.mapScene
end

function sioFightVoApi:setDropLayer(dropLayer)
    self.dropLayer=dropLayer
end

function sioFightVoApi:getDropLayer()
    return self.dropLayer
end

function sioFightVoApi:setCurMapRect(curMapRect)
    self.curMapRect=curMapRect
end

-- {lx=clx, rx=crx, ty=cty, by=cby}
function sioFightVoApi:getCurMapRect()
    return self.curMapRect
end

function sioFightVoApi:setPanelLayer(panelLayer)
    self.panelLayer=panelLayer
end

function sioFightVoApi:getPanelLayer()
    return self.panelLayer
end

function sioFightVoApi:getMonsterBVoTb()
    if self.monsterBVoTb==nil then
        self.monsterBVoTb = {}
    end
    return self.monsterBVoTb
end

function sioFightVoApi:setSkillDialogShowState(value)
    self.skillDialogShowState=value
end

function sioFightVoApi:setFightSceneCloseFun(fightSceneCloseFun)
    self.fightSceneCloseFun=fightSceneCloseFun
end

function sioFightVoApi:closeFightScene()
    return self.fightSceneCloseFun()
end

function sioFightVoApi:isBoss(bvo)
    if bvo.npcState==1 then
        return true
    else
        return false
    end
end

function sioFightVoApi:isBox(bvo)
    if bvo.npcState==2 then
        return true
    else
        return false
    end
end

function sioFightVoApi:isMonster(bvo)
    if bvo.npcState==nil or self:isBoss(bvo) then
        return true
    else
        return false
    end
end

function sioFightVoApi:checkShowSelectSkillDialog(type)
    self.skillDialogWaitNum[type] = math.max(0, self.skillDialogWaitNum[type]-1)
    self.skillDialogIsShow = false

    if self.skillDialogWaitNum[3]>0 then
        self:showSelectSkillPanel_bossTurn(3)
    elseif self.skillDialogWaitNum[2]>0 then
        self:showSelectSkillPanel_bossTurn(1)
    elseif self.skillDialogWaitNum[1]>0 then
        self:showSelectSkillPanel()
    else
        sioFightVoApi:getFgithVo():start()
    end
end

function sioFightVoApi:canGetSkill()
    local getSkillCfgTb = sioSelectSkillVoApi:getSelectBossSkillList()
    if #getSkillCfgTb<1 and isFirst==nil then
        local sVoTb1,sVoTb2 = self.playerVo:getSkillTb()
        local spaceNum1 = 4-#sVoTb1 --武器卡空位
        local spaceNum2 = 4-#sVoTb2 --辅助卡空位
        if spaceNum1<1 and spaceNum2<1 then
            return false
        end
    end
    return true
end

function sioFightVoApi:showSelectSkillPanel(isFirst)
    if self.skillDialogIsShow==true then
        self.skillDialogWaitNum[1] = self.skillDialogWaitNum[1] + 1
        return
    end

    self.skillDialogIsShow=true

    if self:canGetSkill()==false then
        sioFightVoApi:getFgithVo():start()
        return
    end

    require "luascript/script/game/scene/gamedialog/survivorIo/sioSelectSkillDialog"
    local td = sioSelectSkillDialog:new()
    td:init(self.chapterVo.uiLayerNum+1)
end

function sioFightVoApi:showSelectSkillPanel_bossTurn(getNum)
    if self.skillDialogIsShow==true then
        if getNum==3 then
            self.skillDialogWaitNum[3] = self.skillDialogWaitNum[3] + 1
        else
            self.skillDialogWaitNum[2] = self.skillDialogWaitNum[2] + 1
        end
        return
    end

    self.skillDialogIsShow=true

    if self:canGetSkill()==false then
        self.skillDialogIsShow = false
        sioFightVoApi:getFgithVo():start()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zjdmx_fight_no_skill_tips"),30)
        return
    end

    require "luascript/script/game/scene/gamedialog/survivorIo/sioSelectSkillDialog"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioBossSkillTrunSD"
    local td = sioBossSkillTrunSD:new()
    td:init(self.chapterVo.uiLayerNum+1, getNum, type)
end

function sioFightVoApi:showPausePanel(layerNum)
    require "luascript/script/game/scene/gamedialog/survivorIo/sioPauseDialg"
    local td = sioPauseDialg:new()
    td:init(layerNum+1)
end

--结算界面
function sioFightVoApi:showResultPanel(layerNum, isWin, killNum)
    G_setCache("sioFightCache", "")
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            zjdmxVoApi:updateData(sData.data.zjdmx)
            require "luascript/script/game/scene/gamedialog/survivorIo/siofightResultDialog"
            local td = siofightResultDialog:new()
            local initData = {
                layerNum = layerNum + 1,
                width = G_SW,
                height = G_SH,
                titleStr = getlocal(""),
                isWin = isWin,
                chapterId = self.chapterVo.chapterId,
                killNum = killNum,
                dataTb = {},
            }
            td:init(initData)
            FormatItem2(sData.data.reward, true, true)
        end
    end
    socketHelper:zjdmx_battle_over(isWin==1 and 1 or nil,callback)
end






