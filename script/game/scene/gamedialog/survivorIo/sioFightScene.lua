-- 设计前已经提醒过了，说已经尽量改了，现在图就这样，改不了，按图做
-- 后面如果改不如重新做，非要改，单纯加船的话，记得每加一艘船，对应要修改8方向的海浪（坐标，缩放，旋转），冲锋技能8方向（缩放，坐标，旋转），判定区域8方向，正向矩形（坐标，宽高），斜向N个圆（坐标，半径）
-- 怪物是2种，塔防里的小怪，和新加的奇葩boss+玩家
-- 潜规则，奇葩boss只能单独出现，不要出现大量怪物等运算，不然会卡, 冲锋只能用于boss，不能给其他怪，海浪分两种，判定分2种
sioFightScene=commonDialog:new()
function sioFightScene:new(layerNum, chapterId, cacheTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    require "luascript/script/game/scene/gamedialog/survivorIo/sioFightVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioPlayerVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioMonsterVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioChapterVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioMapVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioSelectSkillVoApi"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioBloodVoApi"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioDropVoApi"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioDropVo"
    require "luascript/script/game/scene/gamedialog/survivorIo/sioFightPool"

    G_ap("public/sio/zjdmxFightEff1")
    G_ap("public/sio/zjdmxFightEff2")
    G_ap("public/sio/zjdmxFightBatch")
    G_ap("public/sio/zjdmxFightUI")
    G_ap("public/sio/zjdmxPlayer")
    G_ap("public/sio/zjdmxPlayer2")
    G_ap("public/sio/zjdmxSkill")
    G_ap("public/sio/zjdmx")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")

    if cacheTb then
        self.cacheTb = cacheTb
        self.cacheTb.chapterId = chapterId
    else
        self.cacheTb = nil
    end

    self.chapterId = chapterId
    return nc
end

function sioFightScene:initTableView()
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.isDispose = true
    self:initFightScene()

    local function closeFun(isOpenMainDialog)
        G_setCache("sioFightCache", "")
        G_closeAllCommonDialog()
        zjdmxVoApi:main(self.layerNum)
    end
    sioFightVoApi:setFightSceneCloseFun(closeFun)
    self.isDispose = false
end

function sioFightScene:dispose(isOpenMainDialog)
    zjdmxSoundMag:stopAllSound()
    self.isDispose=true
    G_rp("public/sio/zjdmxFightEff1")
    G_rp("public/sio/zjdmxFightEff2")
    G_rp("public/sio/zjdmxFightBatch")
    G_rp("public/sio/zjdmxFightUI")
    G_rp("public/sio/zjdmxPlayer")
    G_rp("public/sio/zjdmxPlayer2")
    G_rp("public/sio/zjdmxSkill")
    G_rp("public/sio/zjdmx")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage3.png")

    self.chapterVo:dispose()
    self.mapVo:dispose()
    sioFightPool:dispose()
    sioDropVoApi:dispose()
    for k,v in pairs(self.mVoList) do
        v:dispose()
    end

    if self.fightScene and tolua.cast(self.fightScene, "CCLayer") then
        self.fightScene:stopAllActions()
        self.fightScene:removeFromParentAndCleanup(true)
        self.fightScene = nil
    end
    
    sioFightVoApi:dispose()

    -- SimpleAudioEngine:sharedEngine():stopEffect(self.playID)
    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.backGround)
    self = nil
end

function sioFightScene:initFightScene()
    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.battleGround)

    local childNum_map=1 --地图
    local childNum_bullet_bottom=2 --地板层武器特效，（毒，火)
    local childNum_drop=3 --掉落物
    local childNum_monster=4 --怪物
    local childNum_monster2=5 --放怪物优化层不能放的东西，比如圆形进度条
    local childNum_bullet=5 --默认武器层（飞镖，子弹）
    local childNum_blood=6 --掉血
    -- local childNum_ui=7 --UI层
    -- local childNum_panel=8 --弹窗层

    self.fightScene = CCLayer:create()
    self.fightScene:setAnchorPoint(ccp(0, 0))
    self.fightScene:setPosition(0, 0)
    self.bgLayer:addChild(self.fightScene)

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setTouchEnabled(true)
    local function joyTouchhandler(...)

        return self:joyTouchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(joyTouchhandler, false, -(self.layerNum - 1) * 20 - 4, false)
    self.scrollLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.scrollLayer:setPosition(0, 0)
    self.fightScene:addChild(self.scrollLayer)
    
    self.moveLayer=CCNode:create()
    self.fightScene:addChild(self.moveLayer, 1)
    sioFightVoApi:setMoveLayer(self.moveLayer)

    sioFightVoApi:setFightScene(self.fightScene)

    self.uiLayer=CCNode:create()
    self.fightScene:addChild(self.uiLayer, 2)

    self.panelLayer=CCNode:create()
    self.fightScene:addChild(self.panelLayer, 3)
    sioFightVoApi:setPanelLayer(self.panelLayer)

    self.mapLayer=CCNode:create()
    self.moveLayer:addChild(self.mapLayer, childNum_map)
    sioFightVoApi:setMapScene(self.mapLayer)

    self.bulletBottomLayer=CCNode:create()
    self.moveLayer:addChild(self.bulletBottomLayer, childNum_bullet_bottom)

    self.dropLayer=CCSpriteBatchNode:create("public/sio/zjdmxFightBatch.pvr.ccz")
    self.moveLayer:addChild(self.dropLayer, childNum_drop)
    sioFightVoApi:setDropLayer(self.dropLayer)

    self.monsterLayer=CCNode:create()
    self.moveLayer:addChild(self.monsterLayer, childNum_monster)
    sioFightVoApi:setMonsterLayer(self.monsterLayer)

    self.monsterLayer2=CCNode:create()
    self.moveLayer:addChild(self.monsterLayer2, childNum_monster2)
    sioFightVoApi:setMonsterLayer2(self.monsterLayer2)

    self.bulletLayer=CCNode:create()--CCSpriteBatchNode:create("public/sio/zjdmxFightBatch.pvr.ccz")
    self.moveLayer:addChild(self.bulletLayer, childNum_bullet)
    sioFightVoApi:setBulletLayer(self.bulletLayer)

    self.bulletLayer_yh=CCSpriteBatchNode:create("public/sio/zjdmxFightBatch.pvr.ccz")
    self.moveLayer:addChild(self.bulletLayer_yh, childNum_bullet)

    self.bulletLayerMonster=CCNode:create()--CCSpriteBatchNode:create("public/sio/zjdmxFightBatchMonsterSkill.pvr.ccz")
    self.moveLayer:addChild(self.bulletLayerMonster, childNum_bullet)
    sioFightVoApi:setBulletLayerMonster(self.bulletLayerMonster)

    self.bloodLayer=CCSpriteBatchNode:create("public/sio/zjdmxFightBatch.pvr.ccz")
    self.moveLayer:addChild(self.bloodLayer, childNum_blood)
    sioFightVoApi:setBloodLayer(self.bloodLayer)

    self.oldJoystickCp=ccp(320,150)
    self.joystickCp=self.oldJoystickCp--摇杆位置
    self.joystickDis=100 --摇杆内球移动半径
    self.ftCount=1 --用来fastTick记次数
    self.checkNum=2 --跳帧检测，跳几次 2性价比最高
    self.mVoList={} --存活怪物列表

    self.playerVo=sioPlayerVo:new()
    self.playerVo:initData(self.bulletBottomLayer, self.bulletLayer, self.cacheTb, self.bulletLayer_yh)
    sioFightVoApi:setPlayerVo(self.playerVo)

    self.fightVo=sioFightVo:new()
    self.fightVo:initData()
    sioFightVoApi:setFgithVo(self.fightVo)

    self.chapterVo=sioChapterVo:new()
    self.chapterVo:initData(self.chapterId, self.mVoList, self.monsterLayer, self.uiLayer, self.cacheTb)
    sioFightVoApi:setChapterVo(self.chapterVo)

    self.mapVo=sioMapVo:new()
    self.mapVo:initMap(self.chapterVo.mapId)
    sioFightVoApi:setMapVo(self.mapVo)

    -- 更改玩家位置到地图中间
    self.playerVo:setCenter()
    self.chapterVo:getAllMakeList()

    self.joystickBkgSp=G_addSp(self.uiLayer, self.joystickCp, "zjdmx_fight_mainUI_handler2.png", {anchorCcp = ccp(0.5, 0.5), childNum = 101})
    self.joystickSp = G_addSp(self.uiLayer, self.joystickCp, "zjdmx_fight_mainUI_handler.png", {anchorCcp = ccp(0.5, 0.5), childNum = 102})

    -- local function tmpFastTick(dt)
    --     return self:fastTick(dt)
    -- end
    -- self.fastTickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpFastTick, 0, false)

    -- local function tmpTick(dt)
    --     return self:tick(dt)
    -- end
    -- self.tickID = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpTick, 1, false)

    self.chapterVo:initUI(self.uiLayer, self)
    self:startGame()
    -- if self.cacheTb and #self.cacheTb.hasSkillIdTb>0 then
    -- else
    --     sioFightVoApi:getFgithVo():pause()
    --     sioFightVoApi:showSelectSkillPanel(true)
    -- end

    -- return self.fightScene
end

function sioFightScene:startGame()
    sioFightVoApi:getFgithVo():start()
end

function sioFightScene:makeMonster(dt)
    if self.chapterVo then
        self.chapterVo:makeMonster(dt)
    end
end

function sioFightScene:monsterMove(dt)
    local px,py=self.playerVo:getPos()
    local playerPosTb = ccp(px, py)
    
    -- local skill113Vo = self.playerVo:getskill113Vo()
    -- local skill13r,skill13SpTb,skill13Dmg,skill13br
    -- if skill113Vo then
    --     skill13r,skill13SpTb,skill13Dmg,skill13br=skill113Vo:getSkill13Data()
    -- end

    -- 怪物移动
    local mLen=#self.mVoList
    for i=mLen,1,-1 do
        local v=self.mVoList[i]
        if v.isDie==false and v.mSp then
            local nearDis=10+v.r
            if v:hasSkill901(dt, px, py, nearDis)==false then
                local sx,sy,nearPlayer,curDis=G_moveXY3(v.x, v.y, px, py, v.speed*dt, nearDis)
                v:setPos2(sx, sy, playerPosTb)
                v.nearPlayer=nearPlayer
                v:setNearDis(curDis)
            end
            
            -- 玩家攻击检测
            self.playerVo:checkHit(dt, v)
        else
            table.remove(self.mVoList, i)
        end
    end

    -- 攻击检测过后清理死掉的敌人，有可能是范围攻击，导致随机敌人死亡，未清理掉
    local mLen=#self.mVoList
    for i=mLen,1,-1 do
        local v=self.mVoList[i]
        if v.isDie==true then
            table.remove(self.mVoList, i)
        end
    end

    -- 检查碰撞
    local len=#self.mVoList
    local x1,x2=0,0
    if self.ftCount==self.checkNum then
        for i=1,len do
            local mVo1=self.mVoList[i]
            if sioFightVoApi:isBox(mVo1) then
                break
            end
            local sx,sy=mVo1:getPos()
            for j=1,len do
                local mVo2=self.mVoList[j]
                if sioFightVoApi:isBox(mVo2) then
                    break
                end
                if i~=j and mVo1.isDie==false and mVo2.isDie==false then
                    local dx = mVo2.x - mVo1.x
                    local dy = mVo2.y - mVo1.y
                    local distance = math.sqrt(dx * dx + dy * dy)

                    -- 检测是否发生碰撞（距离小于2倍半径）
                    if distance > 0 and distance < (mVo1.r+mVo2.r) then
                        local overlap = (mVo1.r+mVo2.r) - distance
                        
                        if overlap > 0 then
                            -- 归一化碰撞方向
                            local nx, ny = dx / distance, dy / distance
                            
                            -- 根据质量比例分配位移（假设质量相同
                            local aq = mVo1.quality/(mVo1.quality+mVo2.quality)

                            local moveX = nx * overlap
                            local moveY = ny * overlap
                            
                            -- 应用位移来分离怪物
                            mVo1.x = mVo1.x - moveX * (1-aq)
                            mVo1.y = mVo1.y - moveY * (1-aq)
                            mVo2.x = mVo2.x + moveX * aq
                            mVo2.y = mVo2.y + moveY * aq
                        end
                    end
                end
            end
        end
        for k,v in pairs(self.mVoList) do
            -- if v.nearPlayer==true then
            --     local nearDis=self.playerVo.r+v.r
            --     local sx,sy,nearPlayer=G_moveXY3(v.x, v.y, px, py, 0, nearDis)
            --     if nearPlayer then
            --         v:setPos2(sx, sy, playerPosTb)
            --         self.playerVo:beHit(v)
            --     end
            -- end
            -- 如果怪物距离玩家小于最大碰撞距离，检测是否碰撞
            if self.playerVo:canBeHit()==true then
                local curDis = v:getNearDis()
                if curDis<self.playerVo.r+v.r then
                    if self.playerVo:checkBeHit(v.x, v.y, v.r) then
                        self.playerVo:beHit(v)
                    end
                end
            end
            v:setPos(v:getPos())
            v:att(dt)
        end
    end
    -- print(len, x1, x2)
end

function sioFightScene:changeJoyStickPos(mx, my)
    local jx=self.joystickCp.x
    local jy=self.joystickCp.y
    local rotationNum=getR2(ccp(jx,jy), ccp(mx,my))
    local dis=G_getDistance(jx, jy, mx, my)
    if dis<=self.joystickDis then
        self.joystickSp:setPosition(mx, my)
    else
        local sx,sy = G_getRoyjockPos(mx, my, jx, jy, self.joystickDis, dis)
        self.joystickSp:setPosition(sx, sy)
    end
    return rotationNum
end

function sioFightScene:setJoyStickPos(x,y)
    self.joystickBkgSp:setPosition(x,y)
    self.joystickSp:setPosition(x,y)
    self.joystickCp=ccp(x,y)
    self.isTouchJoySp=self.joystickSp
    self.isTouchJoySp.rotationNum=0
end

function sioFightScene:playerMove(dt)
    local px,py=self.playerVo:getPos()
    local sx,sy,ax,ay=G_moveXY2(px, py, self.isTouchJoySp.rotationNum, self.playerVo:getMoveSpeed()*dt)
    self.playerVo:move(sx, sy, ax, ay)
    self.playerVo:setRotation(self.isTouchJoySp.rotationNum)
end

function sioFightScene:joyTouchEvent(fn, x, y, touch)
    if sioFightVoApi:getFgithVo():isRuning()==false then
        do return end
    end
    local jx=self.joystickCp.x
    local jy=self.joystickCp.y
    if fn == "began" then
        if x>10 and y>10 then
            self:setJoyStickPos(x,y)
            return true
        end
        return false
    elseif fn == "moved" then
        if self.isTouchJoySp==nil then
            return
        end
        self.isTouchJoySp.rotationNum=math.ceil(self:changeJoyStickPos(x, y))
    elseif fn == "ended" then
        if self.isTouchJoySp==nil then
            return
        end
        self:setJoyStickPos(self.oldJoystickCp.x, self.oldJoystickCp.y)
        self.isTouchJoySp=nil
    end
end

function sioFightScene:tick()
    if self.isDispose==true then
        return
    end
    if self.fightVo.fightState ~= 1 then
        if self.isTouchJoySp==nil then
            return
        end
        self:setJoyStickPos(self.oldJoystickCp.x, self.oldJoystickCp.y)
        self.isTouchJoySp=nil
        do return end
    end
    if self.chapterVo and self.chapterVo.tick then
        self.chapterVo:tick()
    end
    if self.playerVo and self.playerVo.tick then
        self.playerVo:tick()
    end
    if self.chapterVo and self.chapterVo.makeOver==true and #self.mVoList<1 then
        self.chapterVo:gameOver(1)
    end
end

function sioFightScene:checkMonsterBVo(dt)
    local mbvoTb = sioFightVoApi:getMonsterBVoTb()
    local mLen=#mbvoTb
    for i=mLen,1,-1 do
        local v=mbvoTb[i]
        v:move(dt)
        if v.isUsing==false then
            table.remove(mbvoTb, i)
        elseif v:checkHit(self.playerVo)==true then
            table.remove(mbvoTb, i)
        end
    end
end

function sioFightScene:fastTick(dt)
    if self.isDispose==true then
        return
    end
    sioBloodVoApi:fastTick(dt)
    if(dt <= 0 or dt >= 1)then
        do return end
    end
    if self.fightVo.fightState ~= 1 then
        if self.isTouchJoySp==nil then
            return
        end
        self:setJoyStickPos(self.oldJoystickCp.x, self.oldJoystickCp.y)
        self.isTouchJoySp=nil
        do return end
    end
    self.chapterVo:fastTick(dt)
    self.playerVo:fastTick(dt)
    sioFightVoApi:setMVoList(self.mVoList)
    self:makeMonster(dt)

    self.ftCount=self.ftCount+1
    if self.ftCount>self.checkNum then
        self.ftCount=1
    end

    if self.isTouchJoySp then
        self:playerMove(dt)
    end

    self:monsterMove(dt)
    self.playerVo:shoot(dt)
    self.playerVo:bMove(dt)

    sioFightVoApi:setMVoList(self.mVoList)
    self:checkMonsterBVo(dt)
end

return sioFightScene