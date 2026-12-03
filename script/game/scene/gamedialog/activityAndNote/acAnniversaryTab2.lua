acAnniversaryTab2=commonDialog:new()

function acAnniversaryTab2:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

    self.pageList={}
    self.layerList={}
    self.pageLayer=nil
	return nc
end	

function acAnniversaryTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    self:update()
    return self.bgLayer
end

function acAnniversaryTab2:updateUI()
	local acVo = acAnniversaryVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
        else
            self:update()
		end
	end
end

function acAnniversaryTab2:update()
    print("refresh tab2")
    local drawState = acAnniversaryVoApi:getPayState()
    if drawState==0 then
        self.drawBtn:setEnabled(false)
        tolua.cast(self.drawBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_scene_get"))
    elseif drawState==1 then
        self.drawBtn:setEnabled(true)
        tolua.cast(self.drawBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_scene_get"))
    else
        self.drawBtn:setEnabled(false)
        tolua.cast(self.drawBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
    end
end

function acAnniversaryTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.pageList={}
    self.layerList={}
    self.pageLayer=nil
    self.tv=nil
end

function acAnniversaryTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg =CCSprite:create("boatImage/mainUi/activity/anniversary_tab2bkg.jpg")
    bkg:setAnchorPoint(ccp(0,1))
    bkg:setPosition(ccp(20,G_VisibleSizeHeight-170))
    self.bgLayer:addChild(bkg)

    if G_getCurChoseLanguage()=="tw" then
        local bkg2 =CCSprite:create("boatImage/mainUi/activity/anniversary_tab2bkg_tw.jpg")
        bkg2:setAnchorPoint(ccp(1,1))
        bkg2:setPosition(ccp(bkg:getPositionX()+bkg:getContentSize().width, bkg:getPositionY()))
        self.bgLayer:addChild(bkg2)
    end

    local vo = acAnniversaryVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,20)
      timeLb:setAnchorPoint(ccp(0,0))
      timeLb:setPosition(332, G_VisibleSizeHeight-315)
      self.bgLayer:addChild(timeLb)
    end

    local bkg_2 = CCSprite:createWithSpriteFrameName("anniversary_tab2bkg2.png")
    bkg_2:setAnchorPoint(ccp(0,1))
    bkg_2:setPosition(ccp(20,bkg:getPositionY()-bkg:getContentSize().height+2))
    self.bgLayer:addChild(bkg_2)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    -- local blendFunc = ccBlendFunc:new()
    -- blendFunc.src = GL_ZERO
    -- blendFunc.dst = GL_ONE_MINUS_SRC_ALPHA
    -- bkg:setBlendFunc(blendFunc)

    -- -- 判断是否生成背景了
    -- if self.nightSpriteBg==nil then
    --     self.nightSpriteBg = CCSprite:createWithSpriteFrameName("anniversary_tab2_mask.png")
    --     if self.nightSpriteBg then
    --         self.nightSpriteBg:setScaleX(bkg:getContentSize().width/self.nightSpriteBg:getContentSize().width)
    --         -- self.nightSpriteBg:setScaleY(bkg:getContentSize().height/self.nightSpriteBg:getContentSize().height*0.2)
    --         self.nightSpriteBg:setAnchorPoint(ccp(0, 1))
    --         self.nightSpriteBg:setPosition(ccp(20,G_VisibleSizeHeight-170))
    --         -- self.nightSpriteBg:setOpacity(120)
    --         -- self.nightSpriteBg:setColor(ccc3(20,10,10))
    --         local blendFunc = ccBlendFunc:new()
    --         blendFunc.src = GL_ONE
    --         blendFunc.dst = GL_ONE_MINUS_DST_ALPHA
    --         self.nightSpriteBg:setBlendFunc(blendFunc)
    --         self.bgLayer:addChild(self.nightSpriteBg)
    --     end
    -- end

    local bkgH = 500
    if G_isIphone5()==false and G_isIphoneX() == false then
        bkgH = 380
    end
    local function nilFun()
    end
    bkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("anniversary_tab2_img3.png",CCRect(60, 60, 1, 1),nilFun);
    local rect=CCSizeMake(G_VisibleSizeWidth-80,bkgH)
    bkg2:setContentSize(rect)
    bkg2:setAnchorPoint(ccp(0,1))
    bkg2:setPosition(ccp(40,G_VisibleSizeHeight-380))
    self.bgLayer:addChild(bkg2);

    self:initPage(bkg2)

    local function nilFun()
    end
    bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("anniversary_bkg3.png",CCRect(60, 60, 1, 1),nilFun);
    local rect=CCSizeMake(G_VisibleSizeWidth-80,160)
    bkg3:setContentSize(rect)
    bkg3:setAnchorPoint(ccp(0,0))
    bkg3:setPosition(ccp(40,30))
    bkg3:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(bkg3);

    local function getIsScrolled()
        return false
    end
    bkg3.getIsScrolled = getIsScrolled

    local payData = acAnniversaryVoApi:getPayData()[1]
    local titleLb = GetTTFLabel(getlocal("activity_anniversary_tab2_payTitle",{payData.needNum}),25)
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(ccp(20, bkg3:getContentSize().height-20))
    bkg3:addChild(titleLb)

    local costItem = FormatItem(payData.reward,nil,true)
    local iconSize=80
    for k,v in pairs(costItem) do
        local icon,iconScale=G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,bkg3)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(20+(k-1)*(iconSize+5),bkg3:getContentSize().height/2-20)
        bkg3:addChild(icon)

        local num=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        num:setAnchorPoint(ccp(1,0))
        num:setPosition(icon:getContentSize().width-10,5)
        icon:addChild(num)
    end

    local function onceBlessHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function payHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.reward then
                    local award=FormatItem(sData.data.reward) or {}
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(award,true)
                end
                if sData.data.anniversary then
                    acAnniversaryVoApi:updata(sData.data.anniversary)
                    self:update()
                end
            end
        end
        socketHelper:anniversaryReq(3,0,payHandler)
    end
    local onceBlessBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onceBlessHandler,nil,getlocal("daily_scene_get"),25,11)
    onceBlessBtn:setAnchorPoint(ccp(1,0.5))
    local onceBlessMenu=CCMenu:createWithItem(onceBlessBtn)
    onceBlessMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    onceBlessMenu:setPosition(ccp(bkg3:getContentSize().width-20, bkg3:getContentSize().height*0.5-20))
    bkg3:addChild(onceBlessMenu)
    self.drawBtn = onceBlessBtn
end

function acAnniversaryTab2:initPage(bkg2)
    local data = acAnniversaryVoApi:getTabAwardList()
    self.rankLength=SizeOfTable(data)
    for i=1,self.rankLength do
        local rankPage=acAnniversaryLR:new(i,self.layerNum,bkg2:getContentSize().height)
        local layer=rankPage:init()
        bkg2:addChild(layer,1)
        layer:setPosition(ccp(0,0))
        self.layerList[i]=layer
        self.pageList[i]=rankPage
    end
    -- self.curPage=self.pageList[playerVoApi:getRank()]
    require "luascript/script/componet/pageDialog"
    self.pageLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        -- self.curPage=self.pageList[topage]
    end
    local posY=bkg2:getContentSize().height*0.5
    local leftBtnPos=ccp(0,posY)
    local rightBtnPos=ccp(G_VisibleSizeWidth-80,posY)
    self.pageLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),bkg2,ccp(0,0),self.layerNum,page,self.layerList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,{"anniversary_tab2_btn3.png","anniversary_tab2_btn2.png"})

    -- local maskSpHeight=bkg2:getContentSize().height
    -- for k=1,2 do
    --     local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
    --     leftMaskSp:setAnchorPoint(ccp(0,1))
    --     leftMaskSp:setPosition(0,bkg2:getPositionY())
    --     leftMaskSp:setScaleX(3)
    --     leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
    --     self.bgLayer:addChild(leftMaskSp)

    --     local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
    --     rightMaskSp:setFlipX(true)
    --     rightMaskSp:setAnchorPoint(ccp(0,1))
    --     rightMaskSp:setScaleX(3)
    --     rightMaskSp:setPosition(G_VisibleSizeWidth-rightMaskSp:getContentSize().width,bkg2:getPositionY())
    --     rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
    --     self.bgLayer:addChild(rightMaskSp)
    -- end
end