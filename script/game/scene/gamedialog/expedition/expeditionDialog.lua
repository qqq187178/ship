expeditionDialog={

}

function expeditionDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.expandIdx={}
    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.bgSize=nil
    self.tv=nil
    self.expandHeight=1920
    self.extendBoxHeight=110 -- 远征宝箱内容的高度
    self.normalHeight=150
    self.extendSpTag=113
    self.timeLbTab={}
  self.isCloseing=false
  self.buffTab={}

    self.xinAn={}
    self.xinLiang={}
    self.raidType=1
    self.boxTb = {}
    self.boxEffTb = {}
    self.pointLbBgTb = {}

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")

    if expeditionVoApi:checkBoxOpenFlag() == true then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/towerDefence/tdSelectChapter.plist")
    end
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

  --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/kuangnuImage.plist")
  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/world_ground.plist")
  -- 地形图片
  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")

-- if platCfg.platCfgNewWayAddTankImage then
  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/newTankImage/t16newImage.plist")
  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/newTankImage/t5newImage.plist")
-- end

    -- 舰队死亡图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/battle/dieImage.plist")
    -- 将领图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    
    -- 烟雾动画
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("WarImage/boomEffect.plist")

    -- 扫荡图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionRaid/expeditionRaidImage.plist")
  
    require "luascript/script/config/gameconfig/expeditionCfg"
    return nc
end

function expeditionDialog:init(layerNum)
    self.layerNum=layerNum
    base:setWait()

    if expeditionVoApi:checkBoxOpenFlag() == true then
        self.expandHeight = self.expandHeight + self.extendBoxHeight
    end

   local size=CCSizeMake(640,G_VisibleSize.height)

	self.isTouch=false
    self.isUseAmi=true
	if layerNum then
		self.layerNum=layerNum
	else
		self.layerNum=4
	end
	local rect=size
	local function touchHander()

	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(144, 53, 1, 1),touchHander)
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)

	local function touchDialog()

	end

	local function touchLuaSpr()

	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),touchLuaSpr);
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,960)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(0)
	touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
	self.bgLayer:addChild(touchDialogBg,1);
	
	self.bgLayer:setPosition(getCenterPoint(sceneGame))

    self:initTableView()
    self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
    sceneGame:addChild(self.bgLayer,self.layerNum)

    self:show()

end

function expeditionDialog:setDisplay(bool)  
  
    if bool==true then
        self.bgLayer:setVisible(true)
    else
        self.bgLayer:setVisible(false)
    end

end


--设置对话框里的tableView
function expeditionDialog:initTableView()
    self:initAllFuncBtnsAndFrame()

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(0)
    base:addNeedRefresh(self)

    if base.ea==1 then
        -- 新增加的扫荡  需修改
        local function raid()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function reCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.raidType=2
                    self:initLoading()
                end
            end
            socketHelper:expeditionRaid(reCallback)
        end
        local raidItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",raid,nil,getlocal("elite_challenge_raid_btn"),G_t8)
        local raidBtn=CCMenu:createWithItem(raidItem)
        raidBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        raidBtn:setAnchorPoint(ccp(1,0.5))
        raidBtn:setPosition(ccp(520,60))
        self.bgLayer:addChild(raidBtn,5)
        self.raidBtn=raidBtn

        local lbBgWidth,lbBgHeight=500,50
        local function touchLuaSpr()
        
        end

        local lbBg, dengjieLb
        local grade = expeditionVoApi:getGrade()
        local gradeStr = getlocal("expendition_dengjie",{grade})
        if expeditionVoApi:checkBoxOpenFlag() == false then
            lbBg=CCSprite:createWithSpriteFrameName("attribute_title.png")
            lbBg:setScaleX(lbBgWidth/lbBg:getContentSize().width)
            lbBg:setScaleY(lbBgHeight/lbBg:getContentSize().height)
            lbBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-125))
            self.bgLayer:addChild(lbBg,3)

            local lbBgx,lbBgy=lbBg:getPositionX()-20,lbBg:getPositionY()
            dengjieLb=GetTTFLabel(gradeStr, G_t9)
            dengjieLb:setPosition(ccp(lbBgx,lbBgy))
            self.bgLayer:addChild(dengjieLb,7)
        else
            lbBg=G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-60), "expedition_gradeTitle.png", {anchorCcp=ccp(0.5, 1), childNum=3})
            dengjieLb = G_addLb(lbBg, getCenterPoint(lbBg), gradeStr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})
            self.dengjieLb=dengjieLb
        end

        self.dengjieLb=dengjieLb

        local starScale=1.8
        local xinWid,xinHei = self.bgLayer:getContentSize().width/2-75,self.bgLayer:getContentSize().height-190
        for i=1,3 do
            local liangStar = CCSprite:createWithSpriteFrameName("StarIcon.png")
            self.bgLayer:addChild(liangStar,7)
            liangStar:setPosition(ccp(xinWid+(i-1)*75, xinHei))
            liangStar:setScale(starScale)

            local anStar = CCSprite:createWithSpriteFrameName("gameoverstar_black.png")
            self.bgLayer:addChild(anStar,7)
            anStar:setPosition(ccp(xinWid+(i-1)*75, xinHei))
            anStar:setScaleY(liangStar:getContentSize().height/anStar:getContentSize().height*starScale)
            anStar:setScaleX(liangStar:getContentSize().width/anStar:getContentSize().width*starScale)

            self.xinAn[i]=anStar
            self.xinLiang[i]=liangStar
        end
        self:setdengjieAndxin()
        self:setRaidAndsignAgainBtnPos()
        
        --新增新的扫荡按钮
        local bgWidth
        local function nilFunc()
        end
        local descBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
        descBg:setScaleX(lbBgWidth/descBg:getContentSize().width)
        descBg:setScaleY(lbBgHeight/descBg:getContentSize().height)
        descBg:setPosition(ccp(self.bgLayer:getContentSize().width/2+20,207))
        self.bgLayer:addChild(descBg,3)
        local descBgx,descBgy=descBg:getPositionX()-20,descBg:getPositionY()
        local raidDescStr=getlocal("expeditionRaidDesc",{""})
        local raidDescLb=GetTTFLabelWrap(raidDescStr,G_t5,CCSizeMake(self.bgLayer:getContentSize().width-300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        raidDescLb:setAnchorPoint(ccp(0.5,0.5))
        raidDescLb:setPosition(ccp(descBgx,descBgy))
        self.bgLayer:addChild(raidDescLb,7)
        self.raidDescLb=raidDescLb
        self.descBg=descBg
        -- local leftLineSP=CCSprite:createWithSpriteFrameName("LineCross.png")
        -- leftLineSP:setFlipX(true)
        -- leftLineSP:setPosition(ccp(80,descBgy))
        -- self.bgLayer:addChild(leftLineSP,5)
        -- local rightLineSP=CCSprite:createWithSpriteFrameName("LineCross.png")
        -- rightLineSP:setPosition(ccp(self.bgLayer:getContentSize().width-80,descBgy))
        -- self.bgLayer:addChild(rightLineSP,5)
        -- self.leftLineSP=leftLineSP
        -- self.rightLineSP=rightLineSP

        local function raid2( ... )
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function reCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.raidType=1
                    self:initLoading()
                end
            end
            socketHelper:expeditionRaid(reCallback)
        end
        local btnScale=1.18
        local raidItem2=GetButtonItem("raid_btn.png","raid_btn_down.png","raid_btn_down.png",raid2,nil,nil,0)
        raidItem2:setScale(btnScale)
        local raidBtn2=CCMenu:createWithItem(raidItem2)
        raidBtn2:setTouchPriority(-(self.layerNum-1)*20-4)
        raidBtn2:setAnchorPoint(ccp(0.5,0.5))
        raidBtn2:setPosition(ccp(self.bgLayer:getContentSize().width/2,285))
        self.bgLayer:addChild(raidBtn2,5)
        self.raidBtn2=raidBtn2
        -- local function nilFunc1()
        -- end
        -- local btnLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),nilFunc1);
        -- btnLbBg:setTouchPriority(-(self.layerNum-1)*20-1)
        -- local rect=CCSizeMake(120,40)
        -- btnLbBg:setContentSize(rect)
        -- btnLbBg:setPosition(ccp(raidItem2:getContentSize().width/2-3,15))
        -- raidItem2:addChild(btnLbBg,6)
        -- btnLbBg:setScale(1/btnScale)
        local raidLb=GetTTFLabel(getlocal("elite_challenge_raid_btn"),G_t5)
        raidLb:setAnchorPoint(ccp(0.5,0))
        raidLb:setPosition(ccp(raidItem2:getContentSize().width/2,6))
        raidLb:setScale(1/btnScale)
        raidItem2:addChild(raidLb,1)
        raidLb:setColor(G_ColorYellowPro)

        local isShowRaid,raidIndex=expeditionVoApi:isShowNewRaidBtn()
        if isShowRaid==true and raidIndex and raidIndex>0 then
            if self.descBg then
                self.descBg:setVisible(true)
            end
            local raidDescStr=getlocal("expeditionRaidDesc",{raidIndex})
            if self.raidDescLb then
                self.raidDescLb:setVisible(true)
                self.raidDescLb:setString(raidDescStr)
            end
            if self.raidBtn2 then
                self.raidBtn2:setPosition(ccp(self.bgLayer:getContentSize().width/2,285))
            end
            if self.lineSp3 then
                self.lineSp3:setVisible(true)
            end
            if self.lineSp4 then
                self.lineSp4:setVisible(true)
            end
            -- if self.leftLineSP then
            --     self.leftLineSP:setVisible(true)
            -- end
            -- if self.rightLineSP then
            --     self.rightLineSP:setVisible(true)
            -- end
        else
            if self.descBg then
                self.descBg:setVisible(false)
            end
            if self.raidDescLb then
                self.raidDescLb:setVisible(false)
            end
            if self.raidBtn2 then
                self.raidBtn2:setPosition(ccp(999333,0))
            end
            if self.lineSp3 then
                self.lineSp3:setVisible(false)
            end
            if self.lineSp4 then
                self.lineSp4:setVisible(false)
            end
            -- if self.leftLineSP then
            --     self.leftLineSP:setVisible(false)
            -- end
            -- if self.rightLineSP then
            --     self.rightLineSP:setVisible(false)
            -- end
        end
    end

end

-- 各种按钮和外层的各个页面元素（关闭按钮，标题框等）
function expeditionDialog:initAllFuncBtnsAndFrame()
    if expeditionVoApi:checkBoxOpenFlag() == false then
        self:initOldTop()
        self:initOldBtnLayout()
    else
        self:initNewTop()
        self:initNewBtnLayout()
    end
end

-- i弹板
function expeditionDialog:showInfoSD()
    local td=smallDialog:new()
    local str1 = getlocal("expeditionInfo1")
    local str2 = getlocal("expeditionInfo2")
    local str3 = getlocal("expeditionInfo3")
    local str4 = getlocal("expeditionInfo4")
    local str5 = getlocal("expeditionInfo5")
    local str6 = getlocal("expeditionInfo6")
    local tabStr = {" ",str6,str5,str4,str3,str2,str1," "}
    if base.ea==1 then
        local str7 = getlocal("expeditionInfo7")
        local str8 = getlocal("expeditionInfo8",{expeditionCfg.acount or 3})
        local str9 = getlocal("expeditionInfo9")
        local str10 = getlocal("expeditionInfo10")

        -- 远征宝箱
        if expeditionVoApi:checkBoxOpenFlag() == true then
            local str11 = getlocal("expeditionInfo11")
            local str12 = getlocal("expeditionInfo12")
            local str13 = getlocal("expeditionInfo13")
            tabStr = {" ",str13,str12,str11,str10,str9,str8,str7,str6,str5,str4,str3,str2,str1," "}
        else
            tabStr = {" ",str10,str9,str8,str7,str6,str5,str4,str3,str2,str1," "}
        end
    end


    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20)
    sceneGame:addChild(dialog,self.layerNum+1)
end

-- 重新开始提示弹板
function expeditionDialog:showSignAgainSD()
    local function onConfirm()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionRestartSuccess"),G_t5)
                self:refresh()
            end
        end
        socketHelper:expeditionReset(callback)
    end

    if expeditionVoApi:isAllReward()==false  then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("expeditionNoRewardSure"),nil,self.layerNum+1)
        do return end
    end

    if expeditionVoApi:isHaveLeftTanks() and expeditionVoApi:getWin()==false then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("expeditionHaveTroopsSure"),nil,self.layerNum+1)
        do return end
    end
    
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("expeditionRestart"),nil,self.layerNum+1)
end

function expeditionDialog:showNewSignAgainSD()    
    local function onConfirm()

        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionRestartSuccess"),G_t5)
                self:refresh()
            end
        end

        -- 直接刷新
        local function refreshWithOutReduceFunc()
            socketHelper:expeditionReset(callback)
        end

        -- 降低难度的刷新
        local function refreshAndReduceFunc()
            socketHelper:expeditionReset(callback, 1)
        end

        -- 是否存在降低难度的标志位
        local reduceFlag = expeditionVoApi:getReduceFlag()
        local grade = expeditionVoApi:getGrade() -- 远征等阶
        local gradeDown = expeditionVoApi:getGradeDown()
        if reduceFlag == 1 and grade >= gradeDown and expeditionVoApi:getWin()==false then
            local tipStr = getlocal("expeditionFailGradeSure", {expeditionVoApi:getFailTimeCfg(), gradeDown})
            local subTipStr = getlocal("expedition_optimize_lb2")
            smallDialog:showExpeditionDownGradeSD("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),refreshAndReduceFunc,getlocal("dialog_title_prompt"),tipStr,subTipStr,nil,self.layerNum+1,refreshWithOutReduceFunc,nil,nil,true)
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),refreshWithOutReduceFunc,getlocal("dialog_title_prompt"),getlocal("expeditionRestart"),nil,self.layerNum+1)
        end
    end

    -- 有奖励没领
    if expeditionVoApi:isAllReward()==false  then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("expeditionNoRewardSure"),nil,self.layerNum+1)
        do return end
    end

    -- 还有剩余部队
    if expeditionVoApi:isHaveLeftTanks() and expeditionVoApi:getWin()==false then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("expeditionHaveTroopsSure"),nil,self.layerNum+1)
        do return end
    end
    
    onConfirm()
end

-- 原版的标题
function expeditionDialog:initOldTop()
	local function close()
		PlayEffect(audioCfg.mouseClick)    
		self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(G_SW-closeBtnItem:getContentSize().width, G_SH-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn,10)

    local bgSp1 = CCSprite:createWithSpriteFrameName("expedition_up.png")
    bgSp1:setAnchorPoint(ccp(0.5,1))
    bgSp1:setPosition(ccp(self.bgLayer:getContentSize().width+bgSp1:getContentSize().width/2,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSp1,4)
    local xMove = self.bgLayer:getContentSize().width/2+bgSp1:getContentSize().width/2
    local delayTime = CCDelayTime:create(0.2)
    local moveTo1 = CCMoveBy:create(0.15,CCPointMake(-xMove/2,0))
    local moveTo2 = CCMoveBy:create(0.1,CCPointMake(-xMove/4,0))
    local moveTo3 = CCMoveBy:create(0.05,CCPointMake(-xMove/4,0))
    local acArr = CCArray:create()
    acArr:addObject(delayTime)
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    local seq=CCSequence:create(acArr)
    bgSp1:runAction(seq)

    local bgSpRight = CCSprite:createWithSpriteFrameName("expedition_right.png")
    bgSpRight:setAnchorPoint(ccp(1,1))
    bgSpRight:setPosition(ccp(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSpRight,5)

    local bgSpUp = CCSprite:createWithSpriteFrameName("expedition_down.png")
    bgSpUp:setAnchorPoint(ccp(0.5,1))
    bgSpUp:setFlipY(true)
    bgSpUp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSpUp,3)

    local bgSp2 = CCSprite:createWithSpriteFrameName("expedition_down.png")
    bgSp2:setAnchorPoint(ccp(0.5,0))
    bgSp2:setPosition(ccp(self.bgLayer:getContentSize().width/2,0))
    self.bgLayer:addChild(bgSp2,6)

    local lbSize = 40
    if G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage() == "de" then
        lbSize =25
    end
    local titleLb=GetTTFLabel(getlocal("expedition"),G_t1)
    titleLb:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
    bgSp1:addChild(titleLb,1)

    local function touchLuaSpr()

    end
    -- 按钮底下的板子
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,120)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0.5,0))
    touchDialogBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,0))
    touchDialogBg:setIsSallow(true)
    self.bgLayer:addChild(touchDialogBg,2)
end

-- 新的标题布局
function expeditionDialog:initNewTop()
    -- 标题底图
    local titleBg = G_addScale9Sp(self.bgLayer, ccp(0, G_SH), "td_sel_ui_bkg.png", CCRect(25,25,1,1), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,1), childNum=4} )
    local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("expedition"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})

    -- 关闭按钮
    local function closeHandler()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH), "", "td_sel_ui_closeBtn1.png", "td_sel_ui_closeBtn2.png", closeHandler, {anchorCcp=ccp(1,1), childNum=10, touchNum=4})
    
    -- 按钮底图
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "expedition_btnBg.png", CCRect(5,5,1,1), CCSizeMake(G_SW,190), {anchorCcp=ccp(0,0), touchNum=3, layerNum=self.layerNum, childNum=2} )
end

-- 原版的按钮布局
function expeditionDialog:initOldBtnLayout()
    -- i
    local function showInfo()
        self:showInfoSD()
    end

    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setAnchorPoint(ccp(1,1))
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-85))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer:addChild(infoBtn,3)

    -- 远征商店
    local function goShop()
        expeditionVoApi:showShopDialog(self.layerNum+1)
    end
    local ssz = 25
    if G_getCurChoseLanguage()=="ru" then
        ssz = 20
    end
    local shopItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",goShop,nil,getlocal("expeditionShop"),ssz)
    local shopBtn=CCMenu:createWithItem(shopItem)
    shopBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    shopBtn:setAnchorPoint(ccp(1,0.5))
    shopBtn:setPosition(ccp(120,60))
    self.bgLayer:addChild(shopBtn,5)

    -- 战斗记录
    local function fightRecord()
        expeditionVoApi:showReportListDialog(self.layerNum + 1)
    end
    local fightRecordItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",fightRecord,nil,getlocal("arena_fightRecord"),G_t8)
    local fightRecordBtn=CCMenu:createWithItem(fightRecordItem)
    fightRecordBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    fightRecordBtn:setAnchorPoint(ccp(1,0.5))
    fightRecordBtn:setPosition(ccp(320,60))
    self.bgLayer:addChild(fightRecordBtn,5)

    -- 重新开始
    local function signAgainBtn()
        self:showSignAgainSD()
    end
    self.signAgainItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",signAgainBtn,nil,getlocal("signAgainBtn"),G_t8)
    local signAgainBtn=CCMenu:createWithItem(self.signAgainItem)
    signAgainBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    signAgainBtn:setAnchorPoint(ccp(1,0.5))
    signAgainBtn:setPosition(ccp(520,60))
    self.bgLayer:addChild(signAgainBtn,5)
    self.signAgainBtn=signAgainBtn

    if expeditionVoApi:getLeftNum()<=0 then
       self.signAgainItem:setEnabled(false)
    end

    -- 剩余次数
    local function touchLuaSpr()
        
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(250,50)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-150))
    self.bgLayer:addChild(touchDialogBg,1)

    local yzjSize=25 
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        yzjSize=18
    end
    self.numLb=GetTTFLabel(getlocal("arena_numLeft",{expeditionVoApi:getLeftNum()}),yzjSize)
    self.numLb:setPosition(getCenterPoint(touchDialogBg))
    touchDialogBg:addChild(self.numLb,7)

    -- 远征点
    if base.ea==1 then

        touchDialogBg:setPosition(ccp(self.bgLayer:getContentSize().width-120,150))

        local pointLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),touchLuaSpr);
        pointLbBg:setTouchPriority(-(self.layerNum-1)*20-1)
        local rect=CCSizeMake(250,50)
        pointLbBg:setContentSize(rect)
        pointLbBg:setOpacity(180)
        pointLbBg:setPosition(ccp(120,150))
        self.bgLayer:addChild(pointLbBg,3)

        local sp=CCSprite:createWithSpriteFrameName("expeditionPoint.png")
        sp:setAnchorPoint(ccp(1,0.5))
        sp:setPosition(ccp(pointLbBg:getContentSize().width/2-10,pointLbBg:getContentSize().height/2))
        sp:setScale(0.35)
        pointLbBg:addChild(sp,1)

        self.pointLb=GetTTFLabel(expeditionVoApi:getPoint(),G_t11)
        self.pointLb:setAnchorPoint(ccp(0,0.5))
        self.pointLb:setPosition(ccp(pointLbBg:getContentSize().width/2-0,pointLbBg:getContentSize().height/2))
        pointLbBg:addChild(self.pointLb,1)
        -- self.pointLb:setColor(G_ColorYellowPro)
    end
end

-- 2021.05优化版本按钮布局
function expeditionDialog:initNewBtnLayout()
    -- i
    local function showInfo()
        self:showInfoSD()
    end
    local infoItem, infoBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-45,G_SH-80), "", "new_info_btn.png","new_info_btn_down.png", showInfo, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=3})

    -- 战报按钮
    local reportLb = G_addLb(self.bgLayer, ccp(20,G_SH-120), getlocal("allianceWar_battleReport"), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=3})
    local function fightRecord()
        expeditionVoApi:showReportListDialog(self.layerNum + 1)
    end
    G_addSp(self.bgLayer, ccp(reportLb:getPositionX() + G_getW(reportLb)/2, G_SH-55), "ac_common_img2.png", {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, callFun=fightRecord, childNum=3})


    local bottomBtnY = 35

    -- 远征商店
    local function goShop()
        expeditionVoApi:showShopDialog(self.layerNum+1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(190, bottomBtnY), getlocal("expeditionShop"), "expedition_shopBtn.png","expedition_shopBtn.png", goShop, {anchorCcp=ccp(0.5,0.5), touchNum=4, childNum=5})

    -- 重新开始
    local function signAgainFunc()
        self:showNewSignAgainSD()
    end
    self.signAgainItem, self.signAgainBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(450, bottomBtnY), getlocal("signAgainBtn"), "expedition_resetBtn.png","expedition_resetBtn.png", signAgainFunc, {anchorCcp=ccp(0.5,0.5), touchNum=4, childNum=5})
    if expeditionVoApi:getLeftNum()<=0 then
        self.signAgainItem:setEnabled(false)
    end

    local lbY = 75

    -- 剩余次数
    self.numLb = G_addLb(self.bgLayer, ccp(450, lbY), getlocal("arena_numLeft",{expeditionVoApi:getLeftNum()}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=5})

    -- 远征点数
    if base.ea==1 then
        local sp = G_addSp(self.bgLayer, ccp(185, lbY), "expeditionPoint.png", {anchorCcp=ccp(1, 0.5), childNum=1, scale=0.25, childNum=5})
        self.pointLb = G_addLb(self.bgLayer, ccp(190, lbY), expeditionVoApi:getPoint(), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=5})
    end

    -- 进度条背景
    local proContentBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 100), "expedition_proContentBg.png", CCRect(25,25,1,1), CCSizeMake(420,105), {anchorCcp=ccp(0.5, 0), childNum=6} )

    -- 已击败部队数量或已获得宝箱分数
    self.defeatNumLb = G_addWrapLb(proContentBg, ccp(G_getW(proContentBg)/2, 5), getlocal("expedition_optimize_lb1", {expeditionVoApi:getDefeatNum()}), G_getLS(20,18), G_getW(proContentBg) - 10, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center"})

    -- 箱子进度条
    local barX = G_getW(proContentBg)/2
    local per = expeditionVoApi:getBoxPer()
    local barWidth = 350		
    AddProgramTimer(proContentBg,ccp(barX, 40),111,12,nil,"expedition_proBg.png","expedition_pro.png",131,1,1,nil,nil,1)
    local timerSpriteLv = proContentBg:getChildByTag(111)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    -- timerSpriteLv:setScaleX(barWidth/G_getW(timerSpriteLv))
    self.timerSpriteLv = timerSpriteLv

    local timerSpriteBg=proContentBg:getChildByTag(131)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
    -- timerSpriteBg:setVisible(false)

    local proLbBg = G_addScale9Sp(proContentBg, ccp(barX, 40), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(timerSpriteBg),G_getH(timerSpriteBg)), {anchorCcp=ccp(0.5, 0.5), childNum=3, opacity=0})

    -- 箱子
    local stageCfg = expeditionVoApi:getBoxStageCfg()
    local boxNum = #stageCfg -- 箱子个数
    local perW = barWidth/boxNum

    local pointLbY = G_getH(proLbBg)/2
    local sx = barX - G_getW(proLbBg)/2
    for i = 1, boxNum do
        local posX = perW * i
        -- 数量展示
        local lbBgDark = G_addSp(proLbBg, ccp(posX, pointLbY), "expedition_proNode_bg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local lbBgLight = G_addSp(proLbBg, ccp(posX, pointLbY), "expedition_proNode_bg1.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        self.pointLbBgTb[i] = lbBgLight

        local needNum = stageCfg[i]
        local numLb = G_addLb(proLbBg, ccp(posX, pointLbY), needNum, 16, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        
        -- 箱子
        local function boxTouchFun(a,b,tag)
            local grade = expeditionVoApi:getGrade()
            local boxIndex = tag - 100
            local boxFlag = expeditionVoApi:getBoxFlag(boxIndex)
            if boxFlag == 0 then -- 领取箱子奖励
                local function callFunc()
                    self:refresh()
                end
                expeditionVoApi:getExpeditionBoxReward(boxIndex, callFunc)
            else -- 箱子奖励预览
                local boxRewardCfg = expeditionVoApi:getDailyBoxCfg(boxIndex)

                local rewardTb = FormatItem(boxRewardCfg, nil, true)
                for m,n in pairs(rewardTb) do
                    if n.type == "n" then
                        -- 积分数量公式=基础积分*远征阶数^0.4
                        n.num = math.floor(n.num * grade^0.4)
                    end
                end

                require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog"
                local sd=showRewardDialog:new()
                sd:init(self.layerNum+1,rewardTb," ")
            end
        end

        local scaleValue = 1
        local boxBtn = G_addSp(proLbBg, ccp(posX, pointLbY + 35), "expedition_box1.png", {scale=scaleValue, anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, callFun=boxTouchFun, tag=100+i, touchNum=4, childNum=4, opacity=0})
        
        -- 可领取的
        local boxSp1 = G_addSp(proLbBg, ccp(posX - 10, pointLbY + 30), "expedition_box0.png", {scale=scaleValue, anchorCcp=ccp(0.5, 0.5), childNum=4})
        -- 积分不足的
        local boxSp2 = G_addSp(proLbBg, ccp(posX - 10, pointLbY + 30), "expedition_box1.png", {scale=scaleValue, anchorCcp=ccp(0.5, 0.5), childNum=4})
        -- 领过的
        local boxSp3 = G_addSp(proLbBg, ccp(posX - 10, pointLbY + 30), "expedition_box2.png", {scale=scaleValue, anchorCcp=ccp(0.5, 0.5), childNum=4})
        
        self.boxTb[i] = {sp1=boxSp1, sp2=boxSp2, sp3=boxSp3}

        -- 箱子后面的光效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(ccp(posX - 10, pointLbY + 30))
        lightSp:setVisible(false)
        lightSp:setScale(0.4)
        proLbBg:addChild(lightSp, 3)

        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        self.boxEffTb[i] = lightSp
    end

    -- 更新箱子状态
    self:updateBoxState()
end

function expeditionDialog:updateBoxState()
    local stageCfg = expeditionVoApi:getBoxStageCfg()
    local boxNum = #stageCfg -- 箱子个数
    for i = 1, boxNum do
        local boxFlag = expeditionVoApi:getBoxFlag(i)
        if self.boxTb[i] then
            -- sp1 可领取的 sp2 积分不足的 sp3 领过的
            local sp1 = self.boxTb[i]["sp1"]
            local sp2 = self.boxTb[i]["sp2"]
            local sp3 = self.boxTb[i]["sp3"]

            -- -1 不满足条件 -2 已领取 0 可领取
            if boxFlag == 0 then
                sp1:setVisible(true)
                sp2:setVisible(false)
                sp3:setVisible(false)
            elseif boxFlag == -2 then
                sp1:setVisible(false)
                sp2:setVisible(false)
                sp3:setVisible(true)
            else
                sp1:setVisible(false)
                sp2:setVisible(true)
                sp3:setVisible(false)
            end
        end

        if self.boxEffTb[i] then -- 可领取
            self.boxEffTb[i]:setVisible(boxFlag == 0)
        end

        if self.pointLbBgTb[i] then
            self.pointLbBgTb[i]:setVisible(boxFlag == 0 or boxFlag == -2)
        end
    end
end

--防止找不到图片卡死，跳过动画
function expeditionDialog:raidCallback()
    -- local function reCallback(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true then
            self:refresh()
            local raidStr = getlocal("expeditionRaidSuccess")
            if self.raidType==2 then
                raidStr=getlocal("expeditionRaidAllSuccess")
            end
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),raidStr,nil,self.layerNum+1)
    --     end
    -- end
    -- socketHelper:expeditionRaid(reCallback)
end

function expeditionDialog:initLoading()
    local layer2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local loadingBg2 = CCSprite:create("public/expeditionRaid/expeditionRaidBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local tankBg2=CCSprite:createWithSpriteFrameName("raid_loading_icon.png")
    local tankSp12=CCSprite:createWithSpriteFrameName("raid_loading_nei_quan.png")
    local tankSp22=CCSprite:createWithSpriteFrameName("raid_loading_wai_quan.png")
    local progressBg2=CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local progress2=CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    if layer2 and loadingBg2 and tankBg2 and tankSp12 and tankSp22 and progressBg2 and progress2 then
    else
        self:raidCallback()
        do return end
    end

    self.cLayer1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function ()end)
    self.cLayer1:setTouchPriority(-(self.layerNum-1)*20-5)
    self.cLayer1:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.cLayer1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.cLayer1:setOpacity(215)
    self.bgLayer:addChild(self.cLayer1,11)

    self.cLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    self.cLayer:setTouchPriority(-(self.layerNum-1)*20-5)
    self.cLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.cLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.cLayer:setScale(0.1)
    self.cLayer:runAction(CCScaleTo:create(0.5,1,1))
    self.cLayer:setOpacity(0)
    self.bgLayer:addChild(self.cLayer,12)
    
    local loadingBg = CCSprite:create("public/expeditionRaid/expeditionRaidBg.jpg")
    loadingBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(loadingBg)
    self.loadingBg=loadingBg
    local tankBg=CCSprite:createWithSpriteFrameName("raid_loading_icon.png")
    tankBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    tankBg:setOpacity(150)
    self.cLayer:addChild(tankBg)
    self.tankBg=tankBg

    local acFadeIn = CCFadeTo:create(0.4,255)
    local acFadeOut = CCFadeTo:create(0.4,150)
    local acSeq = CCSequence:createWithTwoActions(acFadeIn,acFadeOut)
    tankBg:runAction(CCRepeatForever:create(acSeq))

    -- 内圈
    local roundPoint1=CCSprite:createWithSpriteFrameName("raid_loading_nei_quan.png")
    roundPoint1:setAnchorPoint(ccp(0.5,0.5))
    roundPoint1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(roundPoint1)
    local rotateBy1=CCRotateBy:create(0.3,90)
    roundPoint1:runAction(CCRepeatForever:create(rotateBy1))
    self.roundPoint1=roundPoint1

    -- 外圈
    local roundPoint2=CCSprite:createWithSpriteFrameName("raid_loading_wai_quan.png")
    roundPoint2:setAnchorPoint(ccp(0.5,0.5))
    roundPoint2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.cLayer:addChild(roundPoint2)
    local rotateBy2=CCRotateBy:create(0.3,-90)
    roundPoint2:runAction(CCRepeatForever:create(rotateBy2))
    self.roundPoint2=roundPoint2

    local progressBg=CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    progressBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
    self.cLayer:addChild(progressBg)
    self.progressBg=progressBg
    self.progress=CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    self.progress=CCProgressTimer:create(self.progress)
    self.progress:setType(kCCProgressTimerTypeBar)
    self.progress:setMidpoint(ccp(0,0))
    self.progress:setBarChangeRate(ccp(1,0))
    self.progress:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 70))
    self.cLayer:addChild(self.progress)

    self.countDown=3
    self.isPlayAnim=true
    local maxSec=3
    local percent=(maxSec - self.countDown)/maxSec*100
    self.progress:setPercentage(percent)

    local txtBg=LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(213,0,2,47),function ()end)
    txtBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60,50))
    txtBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
    self.cLayer:addChild(txtBg)
    local nameSize=25 
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        nameSize=18
    end
    self.loadingTxt=GetTTFLabel(getlocal("expeditionRaidLoadDesc"),nameSize)
    self.loadingTxt:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 130)
    self.cLayer:addChild(self.loadingTxt)

    local function closeCLayer()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.cLayer then
            self.cLayer:removeFromParentAndCleanup(true)
            self.cLayer=nil
        end
        if self.cLayer1 then
            self.cLayer1:removeFromParentAndCleanup(true)
            self.cLayer1=nil
        end
    end
    local closeItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",closeCLayer,11,getlocal("fight_close"),G_t8)
    local closeMenu = CCMenu:createWithItem(closeItem)
    closeMenu:setPosition(ccp(999333,0))
    closeMenu:setTouchPriority(-(self.layerNum-1)*20-11)
    self.cLayer:addChild(closeMenu,3)
    self.closeMenu=closeMenu
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function expeditionDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 1

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,self.expandHeight)

       return  tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
          cell:autorelease()



          local function cellClick(hd,fn,idx)

          end
         
          local width = (self.bgLayer:getContentSize().width)/2
          local challengeNum=expeditionVoApi:getChallengeNum()

          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          --之前循环10次
          for i=1,6 do
            local mapSp = CCSprite:create("scene/world_map_mi.jpg")
            local scale = (self.bgLayer:getContentSize().width)/mapSp:getContentSize().width
            mapSp:setScale(scale)
            mapSp:setAnchorPoint(ccp(0.5,1))
            mapSp:setPosition(width,self.expandHeight-(i-1)*(mapSp:getContentSize().height*scale))
            cell:addChild(mapSp)
          end

          -- 下面多一块远征宝箱的内容，要加长一点
          if expeditionVoApi:checkBoxOpenFlag() == true then
            local extendBg = CCSprite:create("scene/world_map_mi.jpg")
            extendBg:setScaleX(G_getW(self.bgLayer)/G_getW(extendBg))
            extendBg:setScaleY(self.extendBoxHeight/G_getH(extendBg))
            extendBg:setAnchorPoint(ccp(0.5,0))
            extendBg:setPosition(width, 0)
            cell:addChild(extendBg)
          end

          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

          local yy = 50

          local tb = {
          -- {pos={150,self.expandHeight-50-yy},type=1,},
          -- {pos={430,self.expandHeight-50-yy},type=1,},
          -- {pos={260,self.expandHeight-190-yy},type=2,},
          -- {pos={490,self.expandHeight-290-yy},type=1,},
          -- {pos={490,self.expandHeight-460-yy},type=1,},

          -- {pos={120,self.expandHeight-370-yy},type=2,},
          -- {pos={120,self.expandHeight-600-yy},type=1,},
          -- {pos={370,self.expandHeight-600-yy},type=1,},
          -- {pos={510,self.expandHeight-780-yy},type=2,},
          -- {pos={220,self.expandHeight-860-yy},type=1,},

          -- {pos={120,self.expandHeight-1040-yy},type=1,},
          -- {pos={380,self.expandHeight-1040-yy},type=2,},
          -- {pos={500,self.expandHeight-1210-yy},type=1,},
          -- {pos={200,self.expandHeight-1220-yy},type=1,},
          -- {pos={340,self.expandHeight-1400-yy},type=2,},

          -- 新坐标
          {pos={148,self.expandHeight-234-yy},type=1,},
          {pos={492,self.expandHeight-255-yy},type=1,},
          {pos={554,self.expandHeight-439-yy},type=2,},
          {pos={286,self.expandHeight-441-yy},type=1,},
          {pos={114,self.expandHeight-620-yy},type=1,},

          {pos={521,self.expandHeight-656-yy},type=2,},
          {pos={521,self.expandHeight-855-yy},type=1,},
          {pos={286,self.expandHeight-801-yy},type=1,},
          {pos={103,self.expandHeight-969-yy},type=2,},
          {pos={320,self.expandHeight-1053-yy},type=1,},

          {pos={554,self.expandHeight-1163-yy},type=1,},
          {pos={114,self.expandHeight-1292-yy},type=2,},
          {pos={521,self.expandHeight-1410-yy},type=1,},
          {pos={153,self.expandHeight-1549-yy},type=1,},
          {pos={473,self.expandHeight-1669-yy},type=2,},

          }
          local function callBack(object,name,tag)
              if self.tv:getIsScrolled()==true then
                do return end
              end
              print("tag=",tag)
              if tag==expeditionVoApi:getEid() and playerVoApi:getPlayerLevel()>=expeditionCfg.unlockExpUserLvl[expeditionVoApi:getEid()] and expeditionVoApi:getWin()==false  then
                 require "luascript/script/game/scene/gamedialog/expedition/expeditionTargetDialog"
                 local dialog=expeditionTargetDialog:new(expeditionVoApi:getEid(),self)
                 local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400,350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("targetDetails"),true,self.layerNum+1)
                 sceneGame:addChild(layer,self.layerNum+1)
              end

          end
          for k,v in pairs(tb) do
              local bgStr = "expedition_bg.png"
              -- if v.type==2 then
              --    bgStr = "expedition_bg1.png"
              -- end
              local bgSp = LuaCCSprite:createWithSpriteFrameName(bgStr,callBack)
              bgSp:setTag(k)
              bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
              bgSp:setAnchorPoint(ccp(0.5,0.5))
              bgSp:setPosition(ccp(v.pos[1],v.pos[2]))
              cell:addChild(bgSp,5)
              if k>expeditionVoApi:getEid()+2 then
                 bgSp:setVisible(false)
              end
          end

          local roadTb = {
          {pos={175,self.expandHeight-272-yy},rotation=-90,num=3},
          {pos={516,self.expandHeight-290-yy},rotation=-20,num=1},
          {pos={365,self.expandHeight-427-yy},rotation=-90,num=2},
          {pos={176,self.expandHeight-571-yy},rotation=-145,num=2},
          {pos={170,self.expandHeight-650-yy},rotation=-90,num=3},
          {pos={544,self.expandHeight-717-yy},rotation=0,num=1},
          {pos={345,self.expandHeight-811-yy},rotation=-80,num=2},
          {pos={161,self.expandHeight-933-yy},rotation=-135,num=2},
          {pos={147,self.expandHeight-1001-yy},rotation=-70,num=1},
          {pos={340,self.expandHeight-1086-yy},rotation=-67,num=2},
          {pos={177,self.expandHeight-1277-yy},rotation=-105,num=3},
          {pos={124,self.expandHeight-1320-yy},rotation=-75,num=3},
          {pos={194,self.expandHeight-1527-yy},rotation=-105,num=2},
          {pos={198,self.expandHeight-1576-yy},rotation=-70,num=2},

          }
          for k,v in pairs(roadTb) do
              local bgStr = "highway1.png"
              local bgSp = CCSprite:createWithSpriteFrameName(bgStr)
              if v.num>1 then
                 for i=1,v.num-1 do
                    local bgSp1 = CCSprite:createWithSpriteFrameName("highway1.png")
                    bgSp1:setAnchorPoint(ccp(0.5,1))
                    bgSp1:setPosition(ccp(bgSp:getContentSize().width/2,0-(i-1)*bgSp:getContentSize().height))
                    bgSp:addChild(bgSp1)
                 end
              end
              bgSp:setAnchorPoint(ccp(0.5,1))
              bgSp:setRotation(v.rotation)
              bgSp:setPosition(ccp(v.pos[1],v.pos[2]))
              cell:addChild(bgSp,3)
          end
          if playerVoApi:getPlayerLevel()>=expeditionCfg.unlockExpUserLvl[expeditionVoApi:getEid()] then
              if expeditionVoApi:getWin()==false then
                local sp=expeditionVoApi:getShowTank()
                local bg=cell:getChildByTag(expeditionVoApi:getEid())
                sp:setScale(0.7)
                sp:setPosition(ccp(bg:getContentSize().width/2-1,bg:getContentSize().height/2-15))
                bg:addChild(sp)
              end
          else
              if cell:getChildByTag(expeditionVoApi:getEid()) then
                    local sp=CCSprite:createWithSpriteFrameName("cloud.png")
                    sp:setScale(2.3)
                    local bg=cell:getChildByTag(expeditionVoApi:getEid())
                    sp:setPosition(ccp(bg:getPositionX()-30,bg:getPositionY()-40))
                    cell:addChild(sp,6)
              end
          end

          local unLockX = self.bgLayer:getContentSize().width/2
          local unlockTb = {
          {lv=30,pos={unLockX,self.expandHeight-750}},
          {lv=35,pos={unLockX,self.expandHeight-1180}},
          {lv=40,pos={unLockX,self.expandHeight-1400}},
          }

          for k,v in pairs(unlockTb) do

              if playerVoApi:getPlayerLevel()<v.lv then
                  local function touchLuaSpr()
            
                  end
                  local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
                  blackBg:setTouchPriority(-(self.layerNum-1)*20-1)
                  local bgWidth = 210
                  if G_getCurChoseLanguage() =="en" or G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage() =="fr" then
                    bgWidth =350
                  end
                  local rect=CCSizeMake(bgWidth,50)
                  blackBg:setContentSize(rect)
                  blackBg:setOpacity(180)
                  blackBg:setPosition(ccp(v.pos[1],v.pos[2]))
                  cell:addChild(blackBg,10)

                  local unlockLb=GetTTFLabel(getlocal("expeditionunlockLv",{v.lv}),G_t5)
                  unlockLb:setPosition(ccp(blackBg:getContentSize().width/2,blackBg:getContentSize().height/2))
                  blackBg:addChild(unlockLb,7)
                  break
              end
 
          end
          local zhuangshiTb = {

          -- {pos={525,self.expandHeight-370},image="sea_land_1.png",scale=1.1},
          -- {pos={530,self.expandHeight-320},image="ship_die_1.png",scale=0.7},
          -- {pos={100,self.expandHeight-465},image="sea_land_2.png",scale=1.1},
          -- {pos={110,self.expandHeight-400},image="ship_die_2.png",scale=0.7},
          -- {pos={325,self.expandHeight-563},image="ship_die_1.png",scale=1},
          -- {pos={330,self.expandHeight-510},image="sea_land_1.png",scale=0.6,op=200},
          -- -- {pos={275,self.expandHeight-683},image="world_ground_4.png",scale=1.8},
          -- -- {pos={245,self.expandHeight-733},image="world_ground_4.png",scale=1.8},
          -- {pos={100,self.expandHeight-980},image="ship_die_2.png",scale=0.9},
          -- {pos={110,self.expandHeight-920},image="sea_land_1.png",scale=0.6,op=200},
          -- -- {pos={480,self.expandHeight-1100},image="world_ground_1.png",scale=2},
          -- -- {pos={530,self.expandHeight-1170},image="world_ground_4.png",scale=1.8,isFx=true},
          -- {pos={110,self.expandHeight-1590},image="sea_land_1.png",scale=1.1},
          -- {pos={110,self.expandHeight-1510},image="ship_die_1.png",scale=0.7},

          -- 新的坐标
          {pos={608,self.expandHeight-997.5-yy},image="sea_land_3.png",scale=1},
          {pos={9,self.expandHeight-1156.5-yy},image="sea_land_3.png",scale=1},
          {pos={49,self.expandHeight-784-yy},image="ship_die_2.png",scale=1},
          --{pos={344,987-yy},image="ship_die_2.png",scale=1},
          --{pos={337,600-yy},image="ship_die_2.png",scale=1},
          {pos={622.5,self.expandHeight-158-yy},image="ship_die_1.png",scale=1,op=255},
          --{pos={136.5,809-yy},image="ship_die_1.png",scale=1},
          {pos={76.5,self.expandHeight-385-yy},image="sea_land_1.png",scale=1,op=255},
          {pos={690.5,self.expandHeight-524-yy},image="sea_land_1.png",scale=1},
          {pos={239.5,self.expandHeight-1689-yy},image="sea_land_1.png",scale=1,isFx=false},
          {pos={640.5,self.expandHeight-1539-yy},image="sea_land_1.png",scale=1},
          --{pos={382,1373-yy},image="sea_land_2.png",scale=1},
          {pos={642,self.expandHeight-1297-yy},image="sea_land_2.png",scale=1},
          {pos={17,self.expandHeight-1460-yy},image="sea_land_2.png",scale=1},

          }
          for k,v in pairs(zhuangshiTb) do
              local sp = CCSprite:createWithSpriteFrameName(v.image)
              if sp then
                  sp:setPosition(ccp(v.pos[1],v.pos[2]))
                  sp:setScale(v.scale)
                  if v.op then
                     sp:setOpacity(v.op)
                  end
                  if v.isFx then
                    sp:setFlipX(true)
                  end
                  cell:addChild(sp,1)
              else
                  print("v.image",v.image)
              end
          end

          if expeditionVoApi:getEid()+2<challengeNum then
          
            for i=expeditionVoApi:getEid()+3,challengeNum do
              local sp=CCSprite:createWithSpriteFrameName("cloud.png")
              sp:setScale(2.3)
              local bg=cell:getChildByTag(i)
              sp:setPosition(ccp(bg:getPositionX()-30,bg:getPositionY()-40))
              cell:addChild(sp,6)
            end
          end
            
          for i=expeditionVoApi:getEid()+1,expeditionVoApi:getEid()+2 do
              if i<=challengeNum and playerVoApi:getPlayerLevel()>=expeditionCfg.unlockExpUserLvl[i] then
                 local sp=CCSprite:createWithSpriteFrameName("tankQuestionMark.png")
                 local bg=cell:getChildByTag(i)
                 sp:setPosition(ccp(bg:getContentSize().width/2,bg:getContentSize().height/2-7))
                 bg:addChild(sp)
              else
                if cell:getChildByTag(i) then
                    local sp=CCSprite:createWithSpriteFrameName("cloud.png")
                    sp:setScale(2.3)
                    local bg=cell:getChildByTag(i)
                    sp:setPosition(ccp(bg:getPositionX()-30,bg:getPositionY()-40))
                    cell:addChild(sp,6)
                end
              end
          end

          local function rewardCallBack(object,name,tag)
              if self.tv:getIsScrolled()==true then
                do return end
              end
              if expeditionVoApi:isReward(tag) then
                 do return end
              else
                  local function reCallback(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true then
                          local award=FormatItem(sData.data.reward) or {}
                          for k,v in pairs(award) do
                              G_addPlayerAward(v.type,v.key,v.id,v.num)
                              if v.type=="h" and v.eType=="s" then
                                  local sid = "s"..v.id
                                  heroVoApi:addSoul(sid,v.num)
                              end
                          end
                          local point=expeditionVoApi:getRewardPoint(tag)
                          --print("addrewardpoint=",point)
                          local reStr=G_showRewardTip(award,false)
                          reStr=reStr..","..getlocal("expeditionPoints",{point})
                          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),reStr,30)
                          require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
                          newTipSmallDialog:showNewTipsDialog(award,self.layerNum+1)
                          expeditionVoApi:reward(tag)
                          self:refresh()
                          
                      end
                  end
                  socketHelper:expeditionReward(tag,reCallback)
              end
          end



          if expeditionVoApi:getEid()>1 then
            
            local num = expeditionVoApi:getEid()-1
            if expeditionVoApi:getWin() then
               num=challengeNum
            end
            for i=1,num do
              local spStr=""
              if i%3==0 then
                  spStr="goldenBox.png"
                  if expeditionVoApi:isReward(i) then
                     spStr="goldenBoxOpen.png"
                  end
              else
                 spStr="silverBox.png"
                  if expeditionVoApi:isReward(i) then
                     spStr="silverBoxOpen.png"
                  end
              end
              local sp=LuaCCSprite:createWithSpriteFrameName(spStr,rewardCallBack)
              local bg=cell:getChildByTag(i)
              sp:setScale(0.75)
              sp:setTouchPriority(-(self.layerNum-1)*20-3)
              sp:setPosition(ccp(bg:getContentSize().width/2+7,bg:getContentSize().height/2+2))
              sp:setTag(i)
              bg:addChild(sp)
            end
          end

        return cell

   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end
--点击了cell或cell上某个按钮
function expeditionDialog:cellClick(idx)
 if self.tv==nil then
    do
        return
    end
 end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            --self.requires[idx-1000+1]:dispose()
            --self.requires[idx-1000+1]=nil
            --self.allCellsBtn[idx-1000+1]=nil
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

function expeditionDialog:refresh()
    if self.bgLayer ==nil then
        do return end
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if expeditionVoApi:getLeftNum()<=0 then
       if self.signAgainItem then
          self.signAgainItem:setEnabled(false)
       end
    end
    if self.numLb then
        self.numLb=tolua.cast(self.numLb,"CCLabelTTF")
        if self.numLb then
            self.numLb:setString(getlocal("arena_numLeft",{expeditionVoApi:getLeftNum()}))
        end
    end
    if base.ea==1 then
        self:setdengjieAndxin()
        self:setRaidAndsignAgainBtnPos()

        if self.pointLb then
            self.pointLb:setString(expeditionVoApi:getPoint())
        end
        local isShowRaid,raidIndex=expeditionVoApi:isShowNewRaidBtn()
        if isShowRaid==true and raidIndex and raidIndex>0 then
            if self.descBg then
                self.descBg:setVisible(true)
            end
            local raidDescStr=getlocal("expeditionRaidDesc",{raidIndex})
            if self.raidDescLb then
                self.raidDescLb:setVisible(true)
                self.raidDescLb:setString(raidDescStr)
            end
            if self.raidBtn2 then
                self.raidBtn2:setPosition(ccp(self.bgLayer:getContentSize().width/2,285))
            end
            if self.lineSp3 then
                self.lineSp3:setVisible(true)
            end
            if self.lineSp4 then
                self.lineSp4:setVisible(true)
            end
            -- if self.leftLineSP then
            --     self.leftLineSP:setVisible(true)
            -- end
            -- if self.rightLineSP then
            --     self.rightLineSP:setVisible(true)
            -- end
        else
            if self.descBg then
                self.descBg:setVisible(false)
            end
            if self.raidDescLb then
                self.raidDescLb:setVisible(false)
            end
            if self.raidBtn2 then
                self.raidBtn2:setPosition(ccp(999333,0))
            end
            if self.lineSp3 then
                self.lineSp3:setVisible(false)
            end
            if self.lineSp4 then
                self.lineSp4:setVisible(false)
            end
            -- if self.leftLineSP then
            --     self.leftLineSP:setVisible(false)
            -- end
            -- if self.rightLineSP then
            --     self.rightLineSP:setVisible(false)
            -- end
        end
    end
    
    if expeditionVoApi:checkBoxOpenFlag() == true then
        if self.defeatNumLb then
            self.defeatNumLb:setString(getlocal("expedition_optimize_lb1", {expeditionVoApi:getDefeatNum()}))
        end

        if self.timerSpriteLv then
            self.timerSpriteLv:setPercentage(expeditionVoApi:getBoxPer())
        end

        self:updateBoxState()
    end
end

-- 设置等阶和星星
function expeditionDialog:setdengjieAndxin()
    if base.ea==1 then
        local acount = expeditionVoApi:getAcount() or 0
        for i=1,3 do
            if acount>=i then
                if self.xinLiang[i] and self.xinLiang[i].setVisible then
                    self.xinLiang[i]:setVisible(true)
                end
                if self.xinAn[i] and self.xinAn[i].setVisible then
                    self.xinAn[i]:setVisible(false)
                end
            else
                if self.xinLiang[i] and self.xinLiang[i].setVisible then
                    self.xinLiang[i]:setVisible(false)
                end
                if self.xinAn[i] and self.xinAn[i].setVisible then
                    self.xinAn[i]:setVisible(true)
                end
            end
        end

        if  self.dengjieLb then
           self.dengjieLb:setString(getlocal("expendition_dengjie",{expeditionVoApi:getGrade()}))
        end
    end
end

-- 设置扫荡的位置
function expeditionDialog:setRaidAndsignAgainBtnPos()
    if base.ea==1 then
        local acount = expeditionVoApi:getAcount() or 0
        local btnPos = expeditionVoApi:checkBoxOpenFlag() == true and ccp(450, 35) or ccp(520, 60)
        if expeditionVoApi:getWin() or acount<expeditionCfg.acount  then
            self.raidBtn:setPosition(ccp(999333,0))
            self.signAgainBtn:setPosition(btnPos)
            self.signAgainBtn:setVisible(true)
            self.raidBtn:setVisible(false)
        else
            self.raidBtn:setPosition(btnPos)
            self.signAgainBtn:setPosition(ccp(999333,0))
            self.signAgainBtn:setVisible(false)
            self.raidBtn:setVisible(true)
        end
    end
end

function expeditionDialog:tick()
    if self.pointLb then
        self.pointLb:setString(expeditionVoApi:getPoint())
    end
    if base.ea~=1 then
        do return end
    end
    if expeditionVoApi:checkBoxOpenFlag() == true then -- 跨天宝箱进度刷新
        local lastBoxRefreshTs = expeditionVoApi:getLastRefreshTs()
        -- 今天零点的时间戳
        if G_isToday(lastBoxRefreshTs) == false then

            expeditionVoApi:setLastRefreshTs(G_getWeeTs(base.serverTime))
            -- 刷新数据
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self:refresh()
               end
            end
            socketHelper:expeditionGet(callback)
        end
    end
    if self.isPlayAnim==true then
        if self.countDown and self.countDown>0 then
            self.countDown=self.countDown-1
            if self.progress then
                local maxSec=3
                local percent=(maxSec - self.countDown)/maxSec*100
                self.progress:setPercentage(percent)
            end
        else
            self.isPlayAnim=false
            if self.cLayer then
                -- self.cLayer:removeFromParentAndCleanup(true)
                -- self.cLayer=nil

                -- if self.loadingBg then
                --     self.loadingBg:setVisible(false)
                -- end
                if self.tankBg then
                    self.tankBg:setVisible(false)
                end
                -- if self.tankSp1 then
                --     self.tankSp1:setVisible(false)
                -- end
                -- if self.tankSp2 then
                --     self.tankSp2:setVisible(false)
                -- end
                -- if self.wheelTb and SizeOfTable(self.wheelTb)>0 then
                --     for k,v in pairs(self.wheelTb) do
                --         if v and v.setVisible then
                --             v:setVisible(false)
                --         end
                --     end
                -- end
                if self.roundPoint1 then
                    self.roundPoint1:setVisible(false)
                end
                if self.roundPoint2 then
                    self.roundPoint2:setVisible(false)
                end
                if self.progressBg then
                    self.progressBg:setVisible(false)
                end
                if self.progress then
                    self.progress:setVisible(false)
                end

                -- local function reCallback(fn,data)
                --     local ret,sData=base:checkServerData(data)
                --     if ret==true then
                        local raidStr=getlocal("expeditionRaidSuccess")
                        if self.raidType==2 then
                            raidStr=getlocal("expeditionRaidAllSuccess")
                        end
                        -- smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),raidStr,nil,self.layerNum+1)
                        if self.loadingTxt then
                            self.loadingTxt:setString(raidStr)
                        end

                        -- self.addParticleTb={}
                        local function callback1()
                            local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
                            particleS:setPositionType(kCCPositionTypeFree)
                            particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                            particleS:setAutoRemoveOnFinish(true) -- 自动移除
                            self.cLayer:addChild(particleS,10)
                            -- table.insert(self.addParticleTb,particleS)
                            local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
                            particleS2:setPositionType(kCCPositionTypeFree)
                            particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                            particleS2:setAutoRemoveOnFinish(true) -- 自动移除
                            self.cLayer:addChild(particleS2,11)
                            -- table.insert(self.addParticleTb,particleS2)
                        end
                        local function callback2()
                            local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
                            particleS:setPositionType(kCCPositionTypeFree)
                            particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                            particleS:setAutoRemoveOnFinish(true) -- 自动移除
                            self.cLayer:addChild(particleS,12)
                            -- table.insert(self.addParticleTb,particleS)
                        end
                        local function callback3()
                            local function touchHander1()
                            end
                            local raidLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),touchHander1)
                            raidLbBg:setTouchPriority(-(self.layerNum-1)*20-1)
                            local rect=CCSizeMake(250,60)
                            raidLbBg:setContentSize(rect)
                            raidLbBg:setOpacity(150)
                            raidLbBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                            self.cLayer:addChild(raidLbBg,1)

                            local raidFinishLb=GetTTFLabelWrap(getlocal("expeditionRaidFinish"),G_t5,CCSizeMake(self.cLayer:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            raidFinishLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                            self.cLayer:addChild(raidFinishLb,7)
                            raidFinishLb:setColor(G_ColorYellowPro)

                            local acArr1=CCArray:create()
                            local scaleTo1=CCScaleTo:create(0.2,2,2)
                            local scaleTo2=CCScaleTo:create(0.3,1,1)
                            acArr1:addObject(scaleTo1)
                            acArr1:addObject(scaleTo2)
                            local seq1=CCSequence:create(acArr1)
                            raidFinishLb:runAction(seq1)

                            self.closeMenu:setPosition(ccp(self.cLayer:getContentSize().width/2,G_VisibleSizeHeight/2-300))

                            self:refresh()
                        end
                        local acArr=CCArray:create()
                        local callFunc1=CCCallFunc:create(callback1)
                        local callFunc2=CCCallFunc:create(callback2)
                        local callFunc3=CCCallFunc:create(callback3)
                        local delay = CCDelayTime:create(0.5)
                        acArr:addObject(callFunc1)
                        acArr:addObject(delay)
                        acArr:addObject(callFunc2)
                        acArr:addObject(delay)
                        acArr:addObject(callFunc3)
                        local seq=CCSequence:create(acArr)
                        self.cLayer:runAction(seq)
                --     end
                -- end
                -- socketHelper:expeditionRaid(reCallback)
            end
        end
    end
end
function expeditionDialog:close()
  if self.isCloseing==true then
        do return end
    end
    if self.isCloseing==false then
        self.isCloseing=true
    end

    if hasAnim==nil then
        hasAnim=true
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
         if v==self then
             v=nil
             base.commonDialogOpened_WeakTb[k]=nil
             do break end
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    local function realClose()
        return self:realClose()
    end
    if base.allShowedCommonDialog==0 and storyScene.isShowed==false then
                if portScene.clayer~=nil then
                    if sceneController.curIndex==0 then
                        portScene:setShow()
                    elseif sceneController.curIndex==1 then
                        mainLandScene:setShow()
                    elseif sceneController.curIndex==2 then
                        worldScene:setShow()
                    end
                    mainUI:setShow()
                end
    end
   base:removeFromNeedRefresh(self) --停止刷新
   local fc= CCCallFunc:create(realClose)
   local moveTo=CCMoveTo:create((hasAnim==true and 0.3 or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
   local acArr=CCArray:create()
   acArr:addObject(moveTo)
   acArr:addObject(fc)
   local seq=CCSequence:create(acArr)
   self.bgLayer:runAction(seq)

end



function expeditionDialog:realClose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self:dispose()

end
--显示面板,加效果
function expeditionDialog:show()
   local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
   local function callBack()
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setHide()
            elseif sceneController.curIndex==1 then
                mainLandScene:setHide()
            elseif sceneController.curIndex==2 then
                worldScene:setHide()
            end
            
          
            mainUI:setHide()
            --self:getDataByType() --只有Email使用这个方法
        end
       base:cancleWait()
   end
   base.allShowedCommonDialog=base.allShowedCommonDialog+1
   table.insert(base.commonDialogOpened_WeakTb,self)
   local callFunc=CCCallFunc:create(callBack)
   local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
   self.bgLayer:runAction(seq)
end
function expeditionDialog:dispose()
    self.expandIdx=nil
    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.bgSize=nil
    self.tv=nil
    self.expandHeight=nil
    self.extendBoxHeight=nil
    self.normalHeight=nil
    self.extendSpTag=nil
    self.timeLbTab=nil
    self.buffTab=nil
    self.signAgainBtn=nil
    self.raidBtn=nil
    self.xinAn=nil
    self.xinLiang=nil
    self.defeatNumLb=nil
    self.timerSpriteLv=nil
    self.boxTb=nil
    self.boxEffTb=nil
    self.pointLbBgTb=nil
    base:removeFromNeedRefresh(self) --停止刷新
    self=nil
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.pvr.ccz")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/kuangnuImage.plist")
    --CCTextureCache:sharedTextureCache():removeTextureForKey("public/kuangnuImage.pvr.ccz")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/world_ground.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/world_ground.pvr.ccz")

    -- 地形图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")

    -- if platCfg.platCfgNewWayAddTankImage then

      -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/newTankImage/t16newImage.plist")

      -- CCTextureCache:sharedTextureCache():removeTextureForKey("ship/newTankImage/t16newImage.pvr.ccz")

      -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/newTankImage/t5newImage.plist")

      -- CCTextureCache:sharedTextureCache():removeTextureForKey("ship/newTankImage/t5newImage.pvr.ccz")
    -- end

    -- 舰队死亡图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/battle/dieImage.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/battle/dieImage.pvr.ccz")
    -- 将领图片
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroImage.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")
    -- 烟雾动画
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("WarImage/boomEffect.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("WarImage/boomEffect.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionRaid/expeditionRaidImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionRaid/expeditionRaidImage.png")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionRaid/expeditionRaidBg.jpg")

end
