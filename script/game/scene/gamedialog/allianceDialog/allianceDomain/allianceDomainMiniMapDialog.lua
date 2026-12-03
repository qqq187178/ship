allianceDomainMiniMapDialog=commonDialog:new()

function allianceDomainMiniMapDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.mapData = nil
    nc.allPointTb = {}
    nc.allInvaderPointTb = {}--入侵军分布情况
    nc.invaderLayer = nil

    nc.selectPosX = 0
    nc.selectPosY = 0

    nc.labelPosX = nil
    nc.labelPosY = nil
    nc.targetDirectSp = nil

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    return nc
end

-- 初始化地图
function allianceDomainMiniMapDialog:initMap()

    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)
    self.closeBtn = nil

    local titleBg = CCSprite:createWithSpriteFrameName("ad_mini_title.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    self.bgLayer:addChild(titleBg,2)

    local titleLb = GetTTFLabel(getlocal("allianceDomain_mini_map"),28)
    titleLb:setPosition(getCenterPoint(titleBg))
    titleBg:addChild(titleLb)

    if base.youhuaSwitch == 1 then
        --世界地图玩法按钮
        local function showPlayPanel()
            require "luascript/script/game/scene/gamedialog/worldScenePlay/worldScenePlayDialog"
            local td=worldScenePlayDialog:new()
            local dialog=td:init(self.layerNum+1)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local playItem=GetButtonItem("worldScenePlay_btnDown.png","worldScenePlay_btn.png","worldScenePlay_btn.png",showPlayPanel,nil,nil,nil)
        playItem:setAnchorPoint(ccp(1,1))
        playItem:setPosition(G_VisibleSizeWidth,G_VisibleSizeHeight)
        playItem:setScale(0.9)
        local playMenu=CCMenu:createWithItem(playItem)
        playMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        playMenu:setPosition(0,0)
        self.bgLayer:addChild(playMenu,2)
    end

    if base.wl==1 and base.goldmine==1 then
        --世界地图上采集资源的条
        local function showCollectResDialog()
            local function showFunc()
                goldMineVoApi:checkUpdateDailyGems()
                require "luascript/script/game/scene/gamedialog/mineSmallDialog"
                smallDialog:showMineGatherDialog("TaskHeaderBg.png",CCSizeMake(500,750),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1) 
            end
            local xsndVo = activityVoApi:getActivityVo("xsnd")
            if xsndVo~=nil and activityVoApi:isStart(xsndVo) then -- 小试牛刀有个buff会增加钻石的采集量，需要同步一下资源
                G_SyncData(showFunc)
            else
                showFunc()
            end
        end
        local resBarSprite=GetButtonItem("goldmineWordBtn.png","goldmineWordBtn_down.png","goldmineWordBtn_down.png",showCollectResDialog,nil,nil,nil)
        resBarSprite:setAnchorPoint(ccp(0,1))
        resBarSprite:setPosition(0,G_VisibleSizeHeight)
        resBarSprite:setScale(0.9)
        local barMenu=CCMenu:createWithItem(resBarSprite)
        barMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        barMenu:setPosition(0,0)
        self.bgLayer:addChild(barMenu,2)
    end

    self.clayer=CCLayer:create()
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.clayer:setAnchorPoint(ccp(0,0))
    self.clayer:setPosition(ccp(-380,-120))
    self.bgLayer:addChild(self.clayer,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.background=CCSprite:create("public/allianceDomain/aD_miniMap.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.background:setAnchorPoint(ccp(0,0))
    self.background:setPosition(ccp(0,0))
    self.clayer:addChild(self.background)

    self.mapSize = self.background:getContentSize()

    self.invaderLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    self.invaderLayer:setContentSize(self.mapSize)
    self.invaderLayer:setAnchorPoint(ccp(0.5,0.5))
    self.invaderLayer:setPosition(getCenterPoint(self.background))
    self.background:addChild(self.invaderLayer,1)
    self.invaderLayer:setOpacity(0)

    for k,v in pairs(self.mapData) do
        local addLayerNum = 0
        local picName = "ad_mini_land_"..v.mType
        if v.mType==3 and allianceDomainVoApi:checkIsDomainWarStart()==true and allianceDomainVoApi:checkOtherAllianceSignUpByXY(v.x,v.y)==true then
            picName = picName.."_1"
            addLayerNum = 1000
        end
        picName = picName..".png"
        local pointSp = CCSprite:createWithSpriteFrameName(picName)
        pointSp:setPosition(ccp(100+v.x*2,100+(1200-v.y*2)))
        self.background:addChild(pointSp,v.mType+addLayerNum)

        table.insert(self.allPointTb,pointSp)
    end

    local pointBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    pointBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,70))
    pointBg:setAnchorPoint(ccp(0.5,1))
    pointBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80)
    self.bgLayer:addChild(pointBg,2)

    local fontSize = 22
    if G_getCurChoseLanguage()=="de" then
        fontSize = 20
    end

    local posTb = G_getIconSequencePosx(2,G_VisibleSizeWidth/4,G_VisibleSizeWidth/2-115,3)
    local fontStrTb = {getlocal("allianceDomain_mini_map_mymine"),getlocal("city_info_myIsland"),getlocal("allianceDomain_mini_map_domain")}
    for k=1,3 do
        local pointSp = CCSprite:createWithSpriteFrameName("ad_mini_land_"..k..".png")
        pointSp:setPosition(ccp(posTb[k],35))
        pointBg:addChild(pointSp)

        local pointLb = GetTTFLabelWrap(fontStrTb[k],fontSize,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        pointLb:setAnchorPoint(ccp(0,0.5))
        pointLb:setPosition(ccp(pointSp:getPositionX()+pointSp:getContentSize().width/2+5,pointSp:getPositionY()))
        pointBg:addChild(pointLb)
    end

    local starIdx,endIdx = allianceDomainVoApi:getMiniMapIndex()
    local btnStr = getlocal("allianceDomain_mini_map_index",{starIdx,endIdx})
    local function findHandler()
        local function findCallBack(starIdx,endIdx)
            self:formatMapData()
            self:refreshPoint()
            if self.findItem then
                local btnLb = tolua.cast(self.findItem:getChildByTag(102),"CCLabelTTF")
                if btnLb then
                    btnStr = getlocal("allianceDomain_mini_map_index",{starIdx,endIdx})
                    btnLb:setString(btnStr)
                end
            end
        end
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDSelectMiniMap"
        local td=aDSelectMiniMap:new(findCallBack)
        td:init(self.layerNum+1)
    end
    self.findItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",findHandler,101,btnStr,26,102)
    self.findItem:setAnchorPoint(ccp(1,0.5))
    self.findItem:setPosition(ccp(pointBg:getContentSize().width-20,pointBg:getContentSize().height/2+2))
    self.findItem:setScale(0.65)
    local findMenu=CCMenu:createWithItem(self.findItem)
    findMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    findMenu:setPosition(0,0)
    pointBg:addChild(findMenu,2)

    local function closeCallBack()
        self:close()
    end
    local touchPriority = -(self.layerNum-1)*20-5
    local bottomBg = G_addBottomBackBtn(self.bgLayer,closeCallBack,2,touchPriority,G_VisibleSizeWidth-40)

    -- 前往
    local function gotoHandler()
        local posX = self.selectPosX
        local posY = self.selectPosY
        closeCallBack()
        if worldScene then
            worldScene:focus(posX,posY,true)
        end
    end
    local gotoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoHandler,nil,getlocal("activity_heartOfIron_goto"),25)
    gotoItem:setScale(0.85)
    gotoItem:setAnchorPoint(ccp(0,0.5)) 
    gotoItem:setPosition(ccp(40,bottomBg:getContentSize().height/2))
    local gotoBtn=CCMenu:createWithItem(gotoItem)
    gotoBtn:setTouchPriority(touchPriority)
    gotoBtn:setPosition(ccp(0,0))
    bottomBg:addChild(gotoBtn,1)

    local signLb = GetTTFLabel(",",25)
    signLb:setPosition(ccp(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height/2))
    bottomBg:addChild(signLb)

    -- x坐标显示
    self.labelPosX = GetTTFLabel(self.selectPosX,25)
    self.labelPosX:setAnchorPoint(ccp(1,0.5))
    self.labelPosX:setPosition(ccp(signLb:getPositionX()-signLb:getContentSize().width/2-5,signLb:getPositionY()))
    bottomBg:addChild(self.labelPosX)

    -- y坐标显示
    self.labelPosY = GetTTFLabel(self.selectPosY,25)
    self.labelPosY:setAnchorPoint(ccp(0,0.5))
    self.labelPosY:setPosition(ccp(signLb:getPositionX()+signLb:getContentSize().width/2+5,signLb:getPositionY()))
    bottomBg:addChild(self.labelPosY)

    self.targetDirectSp = CCSprite:createWithSpriteFrameName("ad_mini_sign.png")
    self.targetDirectSp:setAnchorPoint(ccp(0.5,0))
    self.targetDirectSp:setPosition(ccp(-999333,0))
    self.background:addChild(self.targetDirectSp,2000)
end

-- 格式化地图数据
-- mType: 1=基地 2=占矿 3=军团领地
-- x,y坐标
function allianceDomainMiniMapDialog:formatMapData()

    self.mapData = {}

    -- 自己的基地
    table.insert(self.mapData,{mType=2,x=playerVoApi:getMapX(),y=playerVoApi:getMapY()})
    
    -- 自己占的矿
    local attackSlot = attackTankSoltVoApi:getAllAttackTankSlots()
    if attackSlot and SizeOfTable(attackSlot)>0 then
        for k,v in pairs(attackSlot) do
            local state = attackTankSoltVoApi:getSlotStateAndTime(v)
            if (state==2 or state==3) and v.seaWarFlag==nil and v.targetid and v.targetid[1] and v.targetid[2] then
                table.insert(self.mapData,{mType=1,x=v.targetid[1],y=v.targetid[2]})
            end
        end
    end

    local myDomainPosX,myDomainPosY = allianceDomainVoApi:getAreaPos()
    local domainData = allianceDomainVoApi:getMiniMapData()
    -- 军团领地
    if domainData then
        local sign
        local posX
        local posY
        local len
        for k,v in pairs(domainData) do
            len = string.len(v)
            sign = string.find(v,",")
            posX = string.sub(v,1,sign-1)
            posY = string.sub(v,sign+1,len)
            local mType = 3
            if tonumber(posX)==tonumber(myDomainPosX) and tonumber(posY)==tonumber(myDomainPosY) then
                mType = 4
            end
            table.insert(self.mapData,{mType=mType,x=tonumber(posX),y=tonumber(posY)})
        end
    end
end

function allianceDomainMiniMapDialog:getDataByType()
    local function getInvaderMapData()
        if allianceDomainVoApi:getNeedRefreshMiniMap()==true then
            local function getMapDataHandler()
                if self and self.bgLayer then
                    self:formatMapData()
                    self:initMap()
                    self:showInvaderPoint()
                end
            end
            local startIdx,endIdx = allianceDomainVoApi:getMiniMapIndex()
            allianceDomainVoApi:requestMiniMap(getMapDataHandler,startIdx,endIdx)
        else
            self:formatMapData()
            self:initMap()
            self:showInvaderPoint()
        end
    end
    invaderVoApi:requestMiniMap(getInvaderMapData)
end

-- 刷新地图上的点
function allianceDomainMiniMapDialog:refreshPoint()

    local starIdx,endIdx = allianceDomainVoApi:getMiniMapIndex()
    local btnStr = getlocal("allianceDomain_mini_map_index",{starIdx,endIdx})
    if self.findItem then
        local nameLb = tolua.cast(self.findItem:getChildByTag(101),"CCLabelTTF")
        if nameLb then
            nameLb:setString(btnStr)
        end
    end

    -- 先移除
    for k,v in pairs(self.allPointTb) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end
    self.allPointTb = {}

    for k,v in pairs(self.mapData) do
        local addLayerNum = 0
        local picName = "ad_mini_land_"..v.mType
        if v.mType==3 and allianceDomainVoApi:checkIsDomainWarStart()==true and allianceDomainVoApi:checkOtherAllianceSignUpByXY(v.x,v.y)==true then
            picName = picName.."_1"
            addLayerNum = 1000
        end
        picName = picName..".png"
        local pointSp = CCSprite:createWithSpriteFrameName(picName)
        pointSp:setPosition(ccp(100+v.x*2,100+(1200-v.y*2)))
        self.background:addChild(pointSp,v.mType+addLayerNum)

        table.insert(self.allPointTb,pointSp)
    end
end


-- 刷新地图上的点
function allianceDomainMiniMapDialog:showInvaderPoint()
    -- 先移除
    for k,v in pairs(self.allInvaderPointTb) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end
    self.allInvaderPointTb = {}
    local invaderMapData = invaderVoApi:getMiniMapData()
    if invaderMapData then
        local totalEnemy = invaderVoApi:getTotalEnemy()
        for k,v in pairs(invaderMapData) do
            local x = math.ceil(k%6)
            if x == 0 then
                x = 6
            end
            local y = math.ceil(k/6)
            local numLv = 0
            local opacity = 0
            -- if v > 330 then
            --     numLv = 3
            --     opacity = 0.7
            -- elseif v > 159 then
            --     numLv = 2
            --     opacity = 0.5
            -- elseif v > 0 then
            --     numLv = 1
            --     opacity = 0.3
            -- end
            if v > 0 then
                local per = v/totalEnemy
                if per > 0.055 then
                    numLv = 4
                    opacity = 0.8
                elseif per > 0.035 then
                    numLv = 3
                    opacity = 0.6
                elseif per > 0.015 then
                    numLv = 2
                    opacity = 0.4
                else
                    numLv = 1
                    opacity = 0.2
                end
            end
            if numLv > 0 then
                local pointSp = CCSprite:createWithSpriteFrameName("invader_mapIcon.png")
                pointSp:setScale(202/pointSp:getContentSize().width)
                pointSp:setPosition(ccp(100+x*200-100,100+(1200-y*200+100)))
                self.invaderLayer:addChild(pointSp,1)
                pointSp:setOpacity(255 * opacity)

                -- local numLb = GetTTFLabel(v,14)
                -- self.invaderLayer:addChild(numLb,2)
                -- numLb:setPosition(pointSp:getPositionX(),pointSp:getPositionY())
                -- numLb:setOpacity(255 * 0.8)
                -- numLb:setColor(G_ColorYellow2)

                table.insert(self.allInvaderPointTb,pointSp)
            end
        end
    end
end

function allianceDomainMiniMapDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or self.firstOldPos~=nil then
            return 0
        end
        self.isMoved=false
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<15 then
            self.isMoved=false
            do return end
        end
        self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x),(curPos.y-self.firstOldPos.y)*3)
        local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
        self.clayer:setPosition(ccp(tmpPos.x,tmpPos.y))
        self:checkBound()
        self.firstOldPos=curPos
        self.isMoving=true
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.isMoving==true then

            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,ccp(tmpToPos.x,tmpToPos.y))
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.clayer:runAction(cceaseOut)
        else
            -- 选择目标点
            self:selectMapPoint(self.firstOldPos)
        end
        self.firstOldPos = nil
    end
end

function allianceDomainMiniMapDialog:selectMapPoint(pos)

    local tmpPosX = pos.x-self.clayer:getPositionX()
    local tmpPosY = pos.y-self.clayer:getPositionY()

    if tmpPosX<101 then
        tmpPosX = 101
    end
    if tmpPosX>(self.mapSize.width-100) then
        tmpPosX = (self.mapSize.width-100)
    end

    if tmpPosY<100 then
        tmpPosY = 100
    end
    if tmpPosY>(self.mapSize.height-102) then
        tmpPosY = (self.mapSize.height-102)
    end

    if self.labelPosX then
        self.selectPosX = tmpPosX-100
        self.selectPosX = G_roundOff(self.selectPosX/2,1)
        self.labelPosX:setString(self.selectPosX)
    end

    if self.labelPosY then
        self.selectPosY = tmpPosY-100
        self.selectPosY = math.ceil(self.selectPosY/2)
        self.selectPosY = 600-self.selectPosY
        self.labelPosY:setString(self.selectPosY)
    end

    self.targetDirectSp:setPosition(ccp(tmpPosX,tmpPosY))
end

function allianceDomainMiniMapDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
    elseif tmpPos.x<G_VisibleSizeWidth - self.mapSize.width then
        tmpPos.x=G_VisibleSizeWidth - self.mapSize.width
    end
    if tmpPos.y>=92 then
        tmpPos.y=92
    elseif tmpPos.y<G_VisibleSizeHeight-77-self.mapSize.height then
        tmpPos.y=G_VisibleSizeHeight-77-self.mapSize.height
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

--设置对话框里的tableView
function allianceDomainMiniMapDialog:initTableView()

end

function allianceDomainMiniMapDialog:dispose()
    self.mapData = nil
    self.allPointTb = nil
    self.allInvaderPointTb = nil
    self.invaderLayer = nil
    self.selectPosX = nil
    self.selectPosY = nil
    self.labelPosX = nil
    self.labelPosY = nil
    self.targetDirectSp = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

end




