--战术组件主面板第三个页签“组件操作”
tacticalMainTab1={}

function tacticalMainTab1:new(upType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    
    self.bottomHeight = nil--底部高度
    self.posBgTb = nil
    self.upType = upType--提升类型（1 升级 2 升星）
    self.selectedSp = nil--选中框
    self.upSelectedPos = nil--升星时手动选择的组件位
    self.bottomBg = nil
    self.strongLb = nil--强度
    self.lightParticleS = nil--升级或升星阶弹出的动画
    --升级、升星按钮
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
    --killRace_header_bg.png
    G_ap("public/killRace/killRaceImage")

    return nc
end

function tacticalMainTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    if self.upType == nil then
        self.upType = 1--初始是升级界面
    end

    self:initMain()--位置主题逻辑
    self:initBottom()

    return self.bgLayer
end

function tacticalMainTab1:initMain()
    local startY = G_VisibleSizeHeight - 80
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mainBg=CCSprite:create("public/tactical/tactical_main_tab1_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.mainBg:setAnchorPoint(ccp(0.5,1))
    self.mainBg:setPosition(G_VisibleSizeWidth/2,startY)
    self.bgLayer:addChild(self.mainBg,1)

    local acPosX,acPosY = self.mainBg:getContentSize().width/2,self.mainBg:getContentSize().height/2+6-42
    self.selectedSp = CCSprite:createWithSpriteFrameName("tacBgline_selectBox.png")
    self.selectedSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(self.selectedSp,15)
    self.selectedSp:setVisible(false)

    local lineCfg = {
        {1,15,45,105,109},
        {2,11,-90,110,9},
        {1,15,135,92,-100},

        {1,15,-45,-95,115},
        {2,11,90,-111,5},
        {1,15,-135,-105,-95}
    }
    for i=1,6 do
        local lineBg = CCSprite:createWithSpriteFrameName("tactical_line"..lineCfg[i][1]..".png")
        lineBg:setAnchorPoint(ccp(0.5,0.5))
        lineBg:setPosition(ccp(self.mainBg:getContentSize().width/2+lineCfg[i][4], self.mainBg:getContentSize().height/2-42+lineCfg[i][5]))
        lineBg:setRotation(lineCfg[i][3])
        self.mainBg:addChild(lineBg,2+i)

        local lineSp=CCSprite:createWithSpriteFrameName("tacPos_1.png")
        local pzArr=CCArray:create()
        local delayTime = 1.8 - lineCfg[i][2] * 0.03
        for kk=1,lineCfg[i][2] do
            local nameStr="tacBgline"..lineCfg[i][1].."_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end

        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.03)
        
        local animate=CCAnimate:create(animation)
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(self.mainBg:getContentSize().width/2+lineCfg[i][4], self.mainBg:getContentSize().height/2-42+lineCfg[i][5]))
        lineSp:setRotation(lineCfg[i][3])
        self.mainBg:addChild(lineSp,8+i)

        local delay = CCDelayTime:create(delayTime)
        local seq=CCSequence:createWithTwoActions(animate,delay)
        local repeatForever=CCRepeatForever:create(seq)
        lineSp:runAction(repeatForever)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        lineSp:setBlendFunc(blendFunc)
    end
    
    local eyeIcon = CCSprite:createWithSpriteFrameName("tactical_main_eye.png")
    eyeIcon:setAnchorPoint(ccp(0.5,0.5))
    eyeIcon:setPosition(ccp(acPosX,acPosY))
    self.mainBg:addChild(eyeIcon,15)

    local eyeAdd = CCSprite:createWithSpriteFrameName("tactical_main_eye2.png")
    eyeAdd:setAnchorPoint(ccp(0.5,0.5))
    eyeAdd:setPosition(getCenterPoint(eyeIcon))
    eyeIcon:addChild(eyeAdd)
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    eyeAdd:setBlendFunc(blendFunc)

    -- 光圈一直转
    local rotate = CCRotateBy:create(0.4,90)
    local rotateForever = CCRepeatForever:create(rotate)
    eyeAdd:runAction(rotateForever)

    self.posBgTb = {}
    startY = self.mainBg:getPositionY() - 90
    local singH = 160--组件位高度
    local bgX,bgY = G_VisibleSizeWidth - 100, startY
    local function showInfo(hd,fn,idx)
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showDetailDialog(self.layerNum+1,idx,self.upType)
    end
    local function showInfo2(tag,object)
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showDetailDialog(self.layerNum+1,tag,self.upType)
    end
    local function selectPosFun(hd,fn,idx)
        PlayEffect(audioCfg.mouseClick)
        if self.upType == 2 then
            self.upSelectedPos = idx
            self:updateSelected()
            self:updateBottomByType()
        else
            tacticalVoApi:showDetailDialog(self.layerNum+1,idx,self.upType)
        end
    end
    for i=1,6 do
        local posBg = LuaCCSprite:createWithSpriteFrameName("tactical_main_pos_bg.png",selectPosFun)
        posBg:setTouchPriority(-(self.layerNum-1)*20-4)
        posBg:setAnchorPoint(ccp(0.5,1))
        posBg:setPosition(CCPointMake(bgX,bgY))
        posBg:setTag(i)
        self.bgLayer:addChild(posBg,2+i)

        local posBgAdd = tacticalVoApi:getTacticalIconByPos(i)
        posBgAdd:setScale(0.75)
        posBgAdd:setAnchorPoint(ccp(0.5,0.5))
        posBgAdd:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2+8))
        posBg:addChild(posBgAdd,1)

        self.posBgTb[i] = posBg

        if i == 3 then
            bgX = 100
            bgY = startY
        else
            bgY = bgY - singH
        end

        local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showInfo)
        addTouchBg:setTouchPriority(-(self.layerNum-1)*20-5)
        addTouchBg:setContentSize(CCSizeMake(50,50))
        addTouchBg:setOpacity(0)
        addTouchBg:setPosition(ccp(20,posBg:getContentSize().height-35))
        posBg:addChild(addTouchBg,3)
        addTouchBg:setTag(i)

        local infoItem = GetButtonItem("tactical_infoBtn.png","tactical_infoBtn_down.png","tactical_infoBtn_down.png",showInfo2,i)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(25,25))
        addTouchBg:addChild(infoBtn)
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)

        local lvLb = GetTTFLabel("",18)
        lvLb:setAnchorPoint(ccp(1,0))
        lvLb:setPosition(ccp(posBg:getContentSize().width - 5,45))
        lvLb:setTag(333)
        posBg:addChild(lvLb,4)

        self:updatePosShow(i)
    end

    self.bottomHeight = startY - singH * 3

    self.strongLb = GetTTFLabelWrap(getlocal("tactical_total_strong",{tacticalVoApi:getMyStrongTotal()}),G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.strongLb:setAnchorPoint(ccp(0.5,0.5))
    self.strongLb:setPosition(ccp(G_VisibleSizeWidth/2, self.bottomHeight + singH/2 + 20))
    self.bgLayer:addChild(self.strongLb,9)

    --同阶效果
    local function effectHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showEffectSDialog(self.layerNum+1)
        -- tacticalVoApi:showUpStarSuccess(1,nil,self.layerNum+1)
    end
    local effectItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",effectHandler,nil,getlocal("tactical_effect"),25)
    local effectMenu=CCMenu:createWithItem(effectItem)
    effectMenu:setPosition(ccp(G_VisibleSizeWidth/2,self.bottomHeight+40))
    effectMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(effectMenu,10)

    local effectSp = CCSprite:createWithSpriteFrameName("tactical_effectBox.png")
    effectSp:setAnchorPoint(ccp(0.5,0.5))
    effectSp:setPosition(ccp(effectItem:getContentSize().width/2,effectItem:getContentSize().height/2+2))
    effectItem:addChild(effectSp,10)
    effectSp:setOpacity(0)
    local fade1 = CCFadeTo:create(1,255)
    local fade2 = CCFadeTo:create(1,0)
    local seq = CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver = CCRepeatForever:create(seq)
    effectSp:runAction(repeatEver)
    if G_isIphone5()==true or G_isIphoneX() == true then
        self.bottomHeight = self.bottomHeight - 80
    else
        self.bottomHeight = self.bottomHeight - 60
    end
end

function tacticalMainTab1:updatePosShow(tPos)
    local posBg = self.posBgTb[tPos]
    if posBg then
        local tVo = tacticalVoApi:getTacticalVoByPos(tPos)
        local showLv = 0
        local starLv = 0
        if tVo then
            showLv = tVo:getLevel()
            starLv = tVo:getStar()
        end
        local lvLb = tolua.cast(posBg:getChildByTag(333),"CCLabelTTF")
        if lvLb then
            lvLb:setString(G_LV()..showLv)
        end

        --芯片
        local iconSize = 40
        local maxNum = 3
        local posX,posY = (posBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,iconSize/2 + 5
        local chipSp
        for j=1,maxNum do
            chipSp = tolua.cast(posBg:getChildByTag(10+j),"CCSprite")
            if chipSp then
                chipSp:removeFromParentAndCleanup(true)
                chipSp = nil
            end
            local chipId,status = tacticalVoApi:getChipByPosAndIndex(tPos,j)
            chipSp = tacticalVoApi:getChipIconById(chipId,status)
            chipSp:setAnchorPoint(ccp(0.5,0.5))
            chipSp:setPosition(ccp(posX,posY))
            chipSp:setScale((iconSize-2)/chipSp:getContentSize().width)
            posBg:addChild(chipSp,5)
            chipSp:setTag(10+j)
            posX = posX + iconSize
        end

        --星级
        iconSize = 18
        maxNum = tacticalVoApi:getMaxStar()
        posX,posY = (posBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,posBg:getContentSize().height - iconSize/2 - 4
        local starPic,starSp
        for s=1,maxNum do
            starSp = tolua.cast(posBg:getChildByTag(100+s),"CCSprite")
            if starSp then
                starSp:removeFromParentAndCleanup(true)
                starSp = nil
            end
            if starLv < s then
                starPic = "tactical_star2.png"
            else
                starPic = "tactical_star1.png"
            end
            starSp = CCSprite:createWithSpriteFrameName(starPic)
            starSp:setAnchorPoint(ccp(0.5,0.5))
            starSp:setPosition(ccp(posX,posY))
            starSp:setScale((iconSize-2)/starSp:getContentSize().width)
            posBg:addChild(starSp,6)
            starSp:setTag(100+s)
            posX = posX + iconSize
        end

        local lightSp = tolua.cast(posBg:getChildByTag(200),"CCSprite")
        if lightSp then
            lightSp:stopAllActions()
            lightSp:removeFromParentAndCleanup(true)
            lightSp = nil
        end
        if self.upType == 1 then
            local upPos = tacticalVoApi:upgradeStartPos()
            if upPos == tPos then--当前可以升级的【组件位】
                lightSp=CCSprite:createWithSpriteFrameName("tacPos_1.png")
                local pzArr=CCArray:create()
                for kk=1,15 do
                    local nameStr="tacPos_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.07)
                local animate=CCAnimate:create(animation)
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2))
                posBg:addChild(lightSp,2)
                local repeatForever=CCRepeatForever:create(animate)
                lightSp:runAction(repeatForever)
                lightSp:setTag(200)
                local blendFunc=ccBlendFunc:new()
                blendFunc.src=GL_SRC_ALPHA
                blendFunc.dst=GL_ONE
                lightSp:setBlendFunc(blendFunc)
            end
        end
    end
end

function tacticalMainTab1:initBottom()
    local btnTb = {}
    local showStr
    local itemArr = CCArray:create()
    local function subTabClick(tag)
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(btnTb) do
            local tabBtnItem = v
            if tabBtnItem:getTag()==tag then
                tabBtnItem:setEnabled(false)
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(11),"CCLabelTTF")
                tabBtnLabel:setColor(G_subTabTitleColorSelected)

            else
                tabBtnItem:setEnabled(true)
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(11),"CCLabelTTF")
                tabBtnLabel:setColor(G_subTabTitleColorUnselected)
            end
        end
        self.upType = tag
        if self.upType == 2 and self.upSelectedPos == nil then
            self.upSelectedPos = 1
        end
        self:update()
    end

    local btnItemH
    for i=1,2 do
        if i == 1 then
            showStr = getlocal("tactical_main_sub1_upLv")
        else
            showStr = getlocal("tactical_main_sub1_upStar")
        end
        local btnItem = CCMenuItemImage:create("newBigTabBtn.jpg","newBigTabBtn_donw.jpg","newBigTabBtn_donw.jpg")
        btnItem:setAnchorPoint(CCPointMake(0,0.5))
        if btnItemH == nil then
            btnItemH = btnItem:getContentSize().height
        end
        btnItem:setPosition(ccp(3+(i-1)*(btnItem:getContentSize().width+2),btnItemH/2))
        btnItem:registerScriptTapHandler(subTabClick)
        btnItem:setTag(i)
        btnTb[i] = btnItem
        
        local lb=GetTTFLabelWrap(showStr,G_subTabTitleSize,CCSizeMake(btnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(btnItem:getContentSize().width/2,btnItem:getContentSize().height/2))
        lb:setTag(11)
        btnItem:addChild(lb)

        if i == self.upType then
            btnItem:setEnabled(false)
            lb:setColor(G_subTabTitleColorSelected)
        else
            btnItem:setEnabled(true)
            lb:setColor(G_subTabTitleColorUnselected)            
        end
        itemArr:addObject(btnItem)
    end
    local btnMenu = CCMenu:createWithArray(itemArr)
    btnMenu:setPosition(ccp(0,self.bottomHeight))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu,12)


    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(G_VisibleSizeWidth/2,self.bottomHeight+45))
    self.bgLayer:addChild(line,13)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr
        if self.upType == 1 then
            tabStr={"\n",getlocal("tactical_sub1_info_11"),"\n",getlocal("tactical_sub1_info_10"),"\n",getlocal("tactical_sub1_info_5"),"\n",getlocal("tactical_sub1_info_4"),"\n",getlocal("tactical_sub1_info_3"),"\n",getlocal("tactical_sub1_info_2"),"\n",getlocal("tactical_sub1_info_1"),"\n"};
        else
            tabStr={"\n",getlocal("tactical_sub1_info_11"),"\n",getlocal("tactical_sub1_info_10"),"\n",getlocal("tactical_sub1_info_9"),"\n",getlocal("tactical_sub1_info_8"),"\n",getlocal("tactical_sub1_info_7",{tacticalVoApi:getMaxStar(),tacticalVoApi:getMaxRankByStar(0)}),"\n",getlocal("tactical_sub1_info_6"),"\n"};
        end
        local tabColor={nil,G_ColorGreen,nil,G_ColorGreen,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-40,self.bottomHeight - 30))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn,14)

    self:updateSelected()
    self:updateBottomByType()
end

function tacticalMainTab1:updateSelected()
    if self.upType == 1 then
        self.selectedSp:setVisible(false)
    else
        if self.upSelectedPos == nil then
            self.upSelectedPos = 1
        end
        local posBg = self.posBgTb[self.upSelectedPos]
        if posBg then
            self.selectedSp:setPosition(posBg:getPositionX(),posBg:getPositionY()-posBg:getContentSize().height/2)
            self.selectedSp:setVisible(true)
        end
    end
end

function tacticalMainTab1:updateBottomByType()
    if self.bottomBg then
       self.bottomBg:removeFromParentAndCleanup(true)
       self.bottomBg = nil
    end
    --下部分背景
    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    self.bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.bottomHeight-10))
    self.bottomBg:setAnchorPoint(ccp(0.5,0))
    self.bottomBg:setPosition(CCPointMake(G_VisibleSize.width/2,10))
    self.bgLayer:addChild(self.bottomBg,11)
    self.bottomBg:setOpacity(0)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    bgSp:setScaleY(self.bottomBg:getContentSize().height/bgSp:getContentSize().height)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0,0))
    bgSp:setPosition(ccp(0,0))
    self.bottomBg:addChild(bgSp)

    local function upCallBack()
        self:update()
        if self.parent then
            self.parent:update(2)
        end
    end
    if self.upType == 1 then--升级
        local upNeedExp = tacticalVoApi:upgradeStartPosNeedExp()
        if upNeedExp == nil then--已满级
            local maxLv=GetTTFLabel(getlocal("alliance_lvmax"),G_t4)
            maxLv:setAnchorPoint(ccp(0.5,0.5))
            maxLv:setPosition(self.bottomBg:getContentSize().width/2,self.bottomBg:getContentSize().height/2)
            self.bottomBg:addChild(maxLv)
        else
            local oldLvTb = {}
            for i=1,6 do
                oldLvTb[i] = tacticalVoApi:getCurBaseByPos(i)
            end

            local expBgSp = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
            expBgSp:setAnchorPoint(ccp(0.5,0.5))
            expBgSp:setPosition(ccp(self.bottomBg:getContentSize().width/2,self.bottomBg:getContentSize().height * 0.68))
            self.bottomBg:addChild(expBgSp)

            local expNameLb = GetTTFLabel(getlocal("armorMatrix_epoor"),G_t17)
            expNameLb:setAnchorPoint(ccp(0.5,0))
            expNameLb:setPosition(ccp(self.bottomBg:getContentSize().width/2,expBgSp:getPositionY() + expBgSp:getContentSize().height/2 + 10))
            self.bottomBg:addChild(expNameLb)

            local myExp = tacticalVoApi:getExp()
            local myExpLb = GetTTFLabel(FormatNumber(myExp),G_t5)
            myExpLb:setAnchorPoint(ccp(0.5,0.5))
            myExpLb:setPosition(ccp(self.bottomBg:getContentSize().width/2,expBgSp:getPositionY()))
            self.bottomBg:addChild(myExpLb)

            local myExpIcon = CCSprite:createWithSpriteFrameName("tactical_expIcon.png")
            myExpIcon:setAnchorPoint(ccp(0.5,0.5))
            myExpIcon:setPosition(ccp(self.bottomBg:getContentSize().width/2-100,expBgSp:getPositionY()))
            self.bottomBg:addChild(myExpIcon)

            local addItem
            local function gotoGetFun(gType,gIndex)
                if gType == "tactical" and self.parent then
                    if gIndex == 1 then--资源获取
                        self.parent:tabClick(2)
                    elseif gIndex == 2 or gIndex == 3 then--分解芯片碎片
                        self.parent:tabClick(1)
                    elseif gIndex == 4 then--刺激探宝
                        tacticalVoApi:showLotteryDialog(self.layerNum)
                        self.parent:close()
                    end
                end
            end

            local function addCallBack()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local getList = tacticalVoApi:getListByPtype("exp")
                local name,pic,desc,id,index,eType,equipId,iconbg = getItem("exp","tac")
                local item={name=name,num=myExp,pic=pic,desc=desc,id=id,type="tac",index=1,key="exp",eType=nil,iconbg=iconbg}
                smallDialog:showItemGetTypeDialog(item,myExp,getList,self.layerNum+1,gotoGetFun)
            end
            addItem=GetButtonItem("addMoreBtn.png","addMoreBtnDown.png","addMoreBtnDown.png",addCallBack)
            addItem:setAnchorPoint(ccp(0.5,0.5))
            local addBtn=CCMenu:createWithItem(addItem)
            addBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            addBtn:setPosition(ccp(self.bottomBg:getContentSize().width/2 + 100,expBgSp:getPositionY()))
            self.bottomBg:addChild(addBtn)

            local needExpIcon = CCSprite:createWithSpriteFrameName("tactical_expIcon.png")
            needExpIcon:setScale(0.5)
            needExpIcon:setPosition(ccp(self.bottomBg:getContentSize().width/2+10,expBgSp:getPositionY()-expBgSp:getContentSize().height/2 - 40))
            needExpIcon:setAnchorPoint(ccp(0,0.5))
            self.bottomBg:addChild(needExpIcon)

            local upNeedExpLb = GetTTFLabel(FormatNumber(upNeedExp),G_t5)
            upNeedExpLb:setAnchorPoint(ccp(1,0.5))
            upNeedExpLb:setPosition(ccp(self.bottomBg:getContentSize().width/2-10,needExpIcon:getPositionY()))
            self.bottomBg:addChild(upNeedExpLb)
            local function doCallBack()
                upCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_upLv_success"),30)
                self:removeLightParticleS()
                self.lightParticleS = {}
                for i=1,6 do
                    local newLv = tacticalVoApi:getCurBaseByPos(i)
                    local posBg = self.posBgTb[i]
                    if posBg and newLv ~= oldLvTb[i] then
                        -- 按钮点击加粒子特效
                        local lightParticle = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
                        lightParticle:setPositionType(kCCPositionTypeFree)
                        lightParticle:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2))
                        posBg:addChild(lightParticle)
                        lightParticle:setScale(0.7)
                        table.insert(self.lightParticleS,lightParticle)
                    end
                end
            end
            
            local function gotoUpgradeLv(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                tacticalVoApi:upgradeLevel(doCallBack)
            end
            local upItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoUpgradeLv,1,getlocal("tactical_btn_upLv"),25,101)
            upItem:setAnchorPoint(ccp(0.5,0.5))
            local upMenu=CCMenu:createWithItem(upItem)
            upMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            self.bottomBg:addChild(upMenu)
            upMenu:setPosition(ccp(self.bottomBg:getContentSize().width/2,needExpIcon:getPositionY()- 56))
            if upNeedExp > myExp then
                upItem:setEnabled(false)
                upNeedExpLb:setColor(G_ColorRed)
            end
        end
    else--升星
        local upLv,upStar,upRank = tacticalVoApi:getUpBaseByPos(self.upSelectedPos)
        if upStar == nil or upRank ==nil then
            local maxStar = tacticalVoApi:getMaxStar()
            local starSpace = 40
            local startX = self.bottomBg:getContentSize().width/2 - (starSpace * maxStar)/2 + starSpace/2
            for i=1,maxStar do
                local starIcon = CCSprite:createWithSpriteFrameName("tactical_star1.png")
                starIcon:setScale((starSpace-2)/starIcon:getContentSize().width)
                starIcon:setAnchorPoint(ccp(0.5,0.5))
                starIcon:setPosition(ccp(startX,self.bottomBg:getContentSize().height*0.68))
                self.bottomBg:addChild(starIcon)
                startX = startX + starSpace
            end
            
            local maxLv=GetTTFLabel(getlocal("alliance_lvmax"),G_t4)
            maxLv:setAnchorPoint(ccp(0.5,0.5))
            maxLv:setPosition(self.bottomBg:getContentSize().width/2,self.bottomBg:getContentSize().height*0.68 - starSpace)
            self.bottomBg:addChild(maxLv)
        else
            local curLv,curStar,curRank = tacticalVoApi:getCurBaseByPos(self.upSelectedPos)

            local upBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")--LuaCCScale9Sprite:createWithSpriteFrameName("tactical_starBg.png",CCRect(49, 23, 2, 2),function ()end)
            upBg:setAnchorPoint(ccp(0.5,0.5))
            upBg:setPosition(CCPointMake(self.bottomBg:getContentSize().width/2,self.bottomBg:getContentSize().height*0.68))
            self.bottomBg:addChild(upBg)

            local curStarAndRankLb = GetTTFLabel(getlocal("tactical_chip_starAndrank",{curStar,curRank}),G_t5)
            curStarAndRankLb:setAnchorPoint(ccp(0.5,0))
            curStarAndRankLb:setPosition(ccp(upBg:getPositionX(),upBg:getPositionY() + upBg:getContentSize().height*0.5 + 10))
            self.bottomBg:addChild(curStarAndRankLb)

            local curX = upBg:getContentSize().width*0.5 - 100
            local curStarSp = CCSprite:createWithSpriteFrameName("tactical_star1.png")
            curStarSp:setScale(24/curStarSp:getContentSize().width)
            curStarSp:setAnchorPoint(ccp(0.5,0.5))
            curStarSp:setPosition(ccp(curX - 10,upBg:getContentSize().height*0.5))
            upBg:addChild(curStarSp)

            local curStarLb = GetTTFLabel(curStar,G_t5)
            curStarLb:setAnchorPoint(ccp(0.5,0.5))
            curStarLb:setPosition(ccp(curX + 10,upBg:getContentSize().height*0.5))
            upBg:addChild(curStarLb)

            local maxStar = tacticalVoApi:getMaxStar()
            local maxRank = tacticalVoApi:getMaxRankByStar(curStar)
            local rankSpace = 22
            local startX = upBg:getContentSize().width/2 - (rankSpace * maxRank)/2 + rankSpace/2
            for i=1,maxRank do
                local rankIcon = CCSprite:createWithSpriteFrameName(i<=curRank and "tactical_rank1.png" or "tactical_rank2.png")
                rankIcon:setAnchorPoint(ccp(0.5,0.5))
                rankIcon:setPosition(ccp(startX,upBg:getContentSize().height*0.5))
                upBg:addChild(rankIcon)
                startX = startX + rankSpace
            end

            local nextX = upBg:getContentSize().width*0.5 + 100
            local nextStarSp = CCSprite:createWithSpriteFrameName("tactical_star2.png")
            nextStarSp:setScale(24/nextStarSp:getContentSize().width)
            nextStarSp:setAnchorPoint(ccp(0.5,0.5))
            nextStarSp:setPosition(ccp(nextX-10,upBg:getContentSize().height*0.5))
            upBg:addChild(nextStarSp)

            local nextStarLb = GetTTFLabel(curStar<maxStar and (curStar+1) or maxStar,G_t5)
            nextStarLb:setAnchorPoint(ccp(0.5,0.5))
            nextStarLb:setPosition(ccp(nextX+10,upBg:getContentSize().height*0.5))
            upBg:addChild(nextStarLb)

            local upCostTb = tacticalVoApi:upStarCost(upStar,upRank)
            local isEnought = true
            local upNeedLv = 0--升级所需组件等级
            local showTb = {}
            local showTotalW = 0
            local function gotoGetFun(gType,gIndex)
                if gType == "tactical" and self.parent then
                    if gIndex == 1 then--资源获取
                        self.parent:tabClick(2)
                    elseif gIndex == 2 or gIndex == 3 then--分解芯片碎片
                        self.parent:tabClick(1)
                    elseif gIndex == 4 then--刺激探宝
                        tacticalVoApi:showLotteryDialog(self.layerNum)
                        self.parent:close()
                    end
                end
            end
            for k,v in pairs(upCostTb) do
                if k == "levelLimit" then
                    upNeedLv = v
                else
                    local hadNum = tacticalVoApi:getPropNumByType(k)
                    if hadNum < v then
                        isEnought = false
                    end

                    local costSpace = 60
                    local iconBar = CCSprite:createWithSpriteFrameName("BlackBg.png")
                    local iconPic = tacticalVoApi:getPropPic(k)
                    local iconSp = CCSprite:createWithSpriteFrameName(iconPic)
                    iconSp:setScale(costSpace/iconSp:getContentSize().width)
                    iconSp:setAnchorPoint(ccp(0,0.5))
                    iconBar:addChild(iconSp)

                    local numLb=GetTTFLabel(getlocal("scheduleChapter",{hadNum,v}),G_t5)
                    numLb:setAnchorPoint(ccp(0,0.5))
                    numLb:setPosition(ccp(50,0))
                    iconBar:addChild(numLb)
                    costSpace = numLb:getPositionX() + numLb:getContentSize().width

                    if hadNum < v then
                        numLb:setColor(G_ColorRed)
                    -- end

                    -- if hadNum == 0 then
                        local function addCallBack(object,name,tag)
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local getList = tacticalVoApi:getListByPtype(k)
                            local name,pic,desc,id,index,eType,equipId,iconbg = getItem(k,"tac")
                            local item={name=name,num=v,pic=pic,desc=desc,id=id,type="tac",index=1,key=k,eType=nil,iconbg=iconbg}
                            smallDialog:showItemGetTypeDialog(item,0,getList,self.layerNum+1,gotoGetFun)
                        end
                        -- 加号
                        local addSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",addCallBack)
                        addSp:setScale(1.2)
                        addSp:setAnchorPoint(ccp(0,0.5))
                        addSp:setPosition(ccp(costSpace+5,numLb:getPositionY()))
                        iconBar:addChild(addSp)
                        addSp:setTouchPriority(-(self.layerNum-1)*20-4)
                        costSpace = costSpace + 5 + addSp:getContentSize().width*1.2 + 20
                    end

                    table.insert(showTb,{iconBar,costSpace})
                    showTotalW = showTotalW + costSpace                    
                end
            end
            local startX,startY = self.bottomBg:getContentSize().width/2 - showTotalW/2,upBg:getPositionY() - upBg:getContentSize().height*0.5 - 26
            for k,v in pairs(showTb) do
                local iconBar = tolua.cast(v[1],"CCSprite")
                if iconBar then
                    iconBar:setOpacity(0)
                    iconBar:setPosition(ccp(startX,startY))
                    self.bottomBg:addChild(iconBar)
                end
                startX = startX + v[2]
            end
            local function doCallBack()
                upCallBack()
                self:removeLightParticleS()
                self.lightParticleS = {}
                local posBg = self.posBgTb[self.upSelectedPos]
                if posBg then
                    -- 按钮点击加粒子特效
                    local lightParticle = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
                    lightParticle:setPositionType(kCCPositionTypeFree)
                    lightParticle:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2))
                    posBg:addChild(lightParticle)
                    lightParticle:setScale(0.7)
                    table.insert(self.lightParticleS,lightParticle)
                end
            end

            local function gotoUpgradeStar(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if curLv < upNeedLv then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_posLvNotEnought",{upNeedLv}),30)
                    do return end
                end
                --显示升星/升阶面板
                local function showUpSuccessPanel()
                    tacticalVoApi:showTacticalUpDialog(self.layerNum+1,self.upSelectedPos,upRank==0 and 2 or 3,doCallBack,{curLv,curStar,curRank})
                end
                local function upStarCallBack()
                    if upRank == 0 then
                        tacticalVoApi:showUpStarSuccess(self.upSelectedPos,nil,self.layerNum+1,showUpSuccessPanel)
                    else
                        showUpSuccessPanel()
                    end
                end
                tacticalVoApi:upgradeStar(self.upSelectedPos,upRank==0,upStarCallBack)
            end
            local upItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoUpgradeStar,1,upRank == 0 and getlocal("tactical_main_sub1_upStar") or getlocal("tactical_main_sub1_upRank"),25,101)
            local upMenu=CCMenu:createWithItem(upItem)
            upMenu:setPosition(ccp(self.bottomBg:getContentSize().width/2,startY - 65))
            upMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            self.bottomBg:addChild(upMenu)
            if isEnought == false then
                upItem:setEnabled(false)
            end
        end
    end
end


function tacticalMainTab1:update()
    self:updateSelected()
    self:updateBottomByType()
    for i=1,6 do
        self:updatePosShow(i)
    end
    if self.strongLb then
        self.strongLb:setString(getlocal("tactical_total_strong",{tacticalVoApi:getMyStrongTotal()}))
    end
end

function tacticalMainTab1:removeLightParticleS()
    if self.lightParticleS~=nil then
        for k,v in pairs(self.lightParticleS) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
        self.lightParticleS = nil
    end
end
function tacticalMainTab1:dispose()
    self:removeLightParticleS()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")
    
    G_rp("public/killRace/killRaceImage")
    
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    
    self.bottomHeight = nil
    self.posBgTb = nil
    self.upType = nil--提升类型（1 升级 2 升星）
    self.selectedSp = nil
    self.upSelectedPos = nil--升星时手动选择的组件位
    self.bottomBg = nil
    self.strongLb = nil
end


