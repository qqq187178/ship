commonDialog={}

function commonDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      doorLayer=nil,       --窗口刷新的时候开门动画等layer
      dialogLayer,         --对话框层
      allTabs={},          --所有的tab页签
      allSubTabs={},          --所有的subTab页签
      bgSize,              --背景尺寸 如果是充满全屏 按照768*1024处理
      tv,                  --cctableView
      selectedTabIndex=0,  --当前选中的tab
      selectedSubTabIndex=0,  --当前选中的subtab
      isMoved=false,       --当前tableview是否被拖动了
      needExpandCellIndex=-1, --当前需要展开的tableViewCell
      titleLabel=nil, --title
      closeBtn, --关闭按钮
      topforbidSp, --顶端遮挡层
      bottomforbidSp, --底部遮挡层
      panelLineBg,--底框
      isCloseing=false, -- 为true则停止一切回调方法进行界面刷新
      oldSelectedTabIndex=0,--上一次选中的tab
      resetVolume=nil,--是否重置声音（用于在设置面板修改音量后关闭面板音量尚未保存，无须重置声音）
      titleSize=26,

      hideTime=0,-- 被隐藏的次数
      useResetTabNew = 0, -- 是否使用新的父类方法重置tab页签
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end 
--bgSrc:背景图片路径 isfullScreen:是否全屏 size:如果不是全屏用来设置背景图片宽高 tabTb:tab页签信息 closeBtnSrc:关闭按钮图片路径 needRefresh:是否需要动态刷新
function commonDialog:init(bgSrc,isfullScreen,size,fullRect,inRect,tabTb,subTabTb,closeBtnSrc,titleStr,needRefresh,layerNum,params)

    if mainUI then
    mainUI:removeParticlesForWorldCup()
    end
    base:setWait()
    if needRefresh~=nil and needRefresh then
        base:addNeedRefresh(self)
    end
    
    if layerNum==nil then
        layerNum=3
    end

    self.dialogLayer=CCLayer:create()
    self.layerNum=layerNum
    local rect=CCSizeMake(1,1)
    local function tmpFunc()
    end
    local forbidBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    forbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    forbidBg:ignoreAnchorPointForPosition(false)
    forbidBg:setAnchorPoint(CCPointMake(0,0))
    forbidBg:setTouchPriority(-(layerNum-1)*20-1)
    forbidBg:setVisible(false)
    local dialogBg
    if base.newMainUi==1 then
        bgSrc = "newUI_common_bg.png"
        dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(320,380,1,1),tmpFunc)
    else
        dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(G_getPanelBgPicName(bgSrc,params),G_getPanelBgRect(inRect,params),tmpFunc)
    end
      
      --local clayer=CCLayer:create()
      self.bgLayer=dialogBg
   
      -- 判断是否需要加开门动画
      if self:needDoor() then
          -- 生成开门动画的layer
          self.doorLayer = CCLayer:create()
          -- 使用32位色读取图片
          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          -- 上边的门
          local upDoorSp = CCSprite:create("boatImage/mainUi/door_up.png")
          -- 下边的门
          local downDoorSp = CCSprite:create("boatImage/mainUi/door_down.png")
          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

          if upDoorSp then
              upDoorSp:setAnchorPoint(ccp(0.5,0))
              upDoorSp:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2-110))
              self.doorLayer:addChild(upDoorSp,2,1001)
              -- 门把手
              local doorHanderSp = CCSprite:createWithSpriteFrameName("door_handle.png")
              doorHanderSp:setPosition(ccp(upDoorSp:getContentSize().width/2+7,doorHanderSp:getContentSize().height/2+21))
              upDoorSp:addChild(doorHanderSp,1,1003)
              local rotate = CCRotateBy:create(1, 90)
              local repeatRotate = CCRepeatForever:create(rotate)
              doorHanderSp:runAction(repeatRotate)
          end
          
          if downDoorSp then
              downDoorSp:setAnchorPoint(ccp(0.5,1))
              downDoorSp:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2+9))
              self.doorLayer:addChild(downDoorSp,1,1002)
          end
          
          self.doorLayer:setPosition(ccp(0,0))
          self.doorLayer:setVisible(false)
          self.bgLayer:addChild(self.doorLayer,100)
      end
      

      --loading动画
      -- local pzFrameName="loading1.png" 
      -- local loadingSp=CCSprite:createWithSpriteFrameName(pzFrameName)
      -- local pzArr=CCArray:create()
      -- for kk=1,10 do
      --     local nameStr="loading"..kk..".png"
      --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
      --     pzArr:addObject(frame)
      -- end
      -- local animation=CCAnimation:createWithSpriteFrames(pzArr)
      -- animation:setDelayPerUnit(0.1)
      -- local animate=CCAnimate:create(animation)
      -- loadingSp:setAnchorPoint(ccp(0.5,0.5))
      -- -- loadingSp:setScale(1/50)
      -- loadingSp:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
      -- local repeatForever=CCRepeatForever:create(animate)
      -- loadingSp:runAction(repeatForever)
      -- self.doorLayer:addChild(loadingSp,2,1003)
      -------------------------------------------------------


      self.dialogLayer:addChild(forbidBg)
      if isfullScreen then
           rect=CCSizeMake(640,G_VisibleSize.height)
      elseif size then
           rect=size
      end
     self.bgSize=rect

      dialogBg:setContentSize(rect)
   dialogBg:ignoreAnchorPointForPosition(false)
      dialogBg:setAnchorPoint(CCPointMake(0.5,0.5))
      dialogBg:setPosition(CCPointMake(G_VisibleSize.width/2,-G_VisibleSize.height/2))
      -- dialogBg:setPosition(getCenterPoint(self.dialogLayer))
      if titleStr~=nil then
        local xOff = 0
        if G_isLongLanguage()==true then
            self.titleLabel = GetTTFLabelWrap(titleStr,22,CCSizeMake(dialogBg:getContentSize().width-220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            --xOff = 20 注掉偏移 有问题再改回
        else
          self.titleLabel = GetTTFLabel(titleStr,G_mainTitleSize)
        end
        self.titleLabel:setPosition(ccp(dialogBg:getContentSize().width/2-xOff,dialogBg:getContentSize().height-40))
        if base.newMainUi==1 then
            self.titleLabel:setColor(G_ColorBuildTitle)
        end
        self.titleLabel:setColor(G_mainTitleColor)
        if titleStr == getlocal("activity_activeShop2_title") or titleStr == getlocal("activity_sjbzl_title") or titleStr == getlocal("activity_sjbqd_title") or titleStr == getlocal("activity_sjb_title") then
            self.titleLabel:setColor(G_ColorWhite)
            self.titleLabel:setPosition(ccp(dialogBg:getContentSize().width/2-xOff,dialogBg:getContentSize().height-30))
        end
        if titleStr == getlocal("activity_qsjc_title") or titleStr == getlocal("ac_qsjc_scxx") then
            self.titleLabel:setPosition(ccp(dialogBg:getContentSize().width/2-xOff,dialogBg:getContentSize().height-30))
            self.titleLabel:setColor(G_ColorWhite)
        end
        if params and params.bgUseParam == true then
            self.titleLabel:setColor(ccc3(188,251,251))
        end
        dialogBg:addChild(self.titleLabel,2);
      end
      
   self.panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,tmpFunc)
   self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-66))
   self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-190))
   self.bgLayer:addChild(self.panelLineBg)

   self:initBg()

    if params and params.tabDisplayType then
        self.tabDisplayType = params.tabDisplayType
    end

    if bgSrc=="newUI_main_bg.png" then

        -- 新版UI的主页与关闭按钮
        local function close()
            PlayEffect(audioCfg.mouseClick,self.resetVolume)    
            return self:close()
        end
        local closeBtnItem = GetButtonItem("newUI_clost_btn.png","newUI_clost_btn_down.png","newUI_clost_btn_down.png",close,nil,nil,nil);
        closeBtnItem:setPosition(0, 0)
        self.closeBtnItem = closeBtnItem
        closeBtnItem:setAnchorPoint(CCPointMake(0,0)) 
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height))
        dialogBg:addChild(self.closeBtn)

        local function gotoMainUI()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick,self.resetVolume)  
            for k,v in pairs(base.commonDialogOpened_WeakTb) do
                local dialog = base.commonDialogOpened_WeakTb[k]
                if dialog~=nil then
                    dialog:close()
                end
            end
        end
        local gotoBtnItem = GetButtonItem("newUI_main_btn.png","newUI_main_btn_down.png","newUI_main_btn_down.png",close,nil,nil,nil);
        gotoBtnItem:setPosition(0, 0)
        gotoBtnItem:setAnchorPoint(CCPointMake(0,0)) 
        local gotoBtn = CCMenu:createWithItem(gotoBtnItem)
        gotoBtn:setTouchPriority(-(layerNum-1)*20-4)
        gotoBtn:setPosition(ccp(0,rect.height-closeBtnItem:getContentSize().height))
        dialogBg:addChild(gotoBtn)
        
    else

        -- 老版UI的主页与关闭按钮
        local function close()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick,self.resetVolume)    
            return self:close()
        end
        local closeBtnItem
        if closeBtnSrc and type(closeBtnSrc) == "table" and closeBtnSrc[1] and closeBtnSrc[2] then
            closeBtnItem = GetButtonItem(closeBtnSrc[1],closeBtnSrc[2],closeBtnSrc[2],close,nil,nil,nil);
        else
            local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
            closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2,close,nil,nil,nil);
        end
    
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0)) 
        self.closeBtnItem = closeBtnItem
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        if bgSrc=="newUI_common_bg.png" then
            self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height+2)) 
        elseif bgSrc == "panelBg_Christmas.png" then
            self.closeBtn:setPosition(ccp(G_SW-80, G_SH-65))
            self.titleLabel:setColor(G_ColorWhite)
        else
            self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width+5,rect.height-closeBtnItem:getContentSize().height))
        end
        dialogBg:addChild(self.closeBtn)

    end

    if tabTb and tabTb[1]==getlocal("ac_anniversary2_tab1") then
      -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
      local xxBkg =CCSprite:create("public/acAnniversary_Bigbg.jpg")
      CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
      CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
      xxBkg:setAnchorPoint(ccp(0.5,1))
      xxBkg:setScaleY((G_VisibleSizeHeight-82)/xxBkg:getContentSize().height)
      xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-80))
      dialogBg:addChild(xxBkg)
    end
    
    local tabBtn=CCMenu:create()
    local tabIndex=0
    local tabBtnItem;
    if tabTb~=nil then
        local titleSize = self.titleSize
        for k,v in pairs(tabTb) do
            local fontSize = 30
            if self.tabDisplayType and self.tabDisplayType=="anniversary2" then
                local picName,picNameDown = "acAnniversary_tabBtn"..k.."2.png","acAnniversary_tabBtn"..k.."1.png"
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
                -- tabBtnItem:setScaleX(115/tabBtnItem:getContentSize().width)
                -- tabBtnItem:setScaleY(60/tabBtnItem:getContentSize().height)
            elseif self.tabDisplayType and self.tabDisplayType=="goodsproce" then
                local picName,picNameDown
                if(k==1)then
                  picName,picNameDown = "acGoodsproce_btnL1.png","acGoodsproce_btnL2.png"
                else
                  picName,picNameDown = "acGoodsproce_btnR1.png","acGoodsproce_btnR2.png"
                end
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            elseif self.tabDisplayType and self.tabDisplayType=="warStatue" then
                tabBtnItem = CCMenuItemImage:create("newBigTabBtn.jpg","newBigTabBtn_donw.jpg","newBigTabBtn_donw.jpg")
                titleSize = G_tabTitleSize - 6
            elseif self.tabDisplayType and self.tabDisplayType=="worldCup22" then
                local picName,picNameDown = "worldCup_tab1.png","worldCup_tab2.png"
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
                if #tabTb == 4 then
                    tabBtnItem:setScaleX(0.75)
                end
            elseif self.tabDisplayType and self.tabDisplayType=="crossDrillSetTroop" then
                local picName,picNameDown = self:getTabBtnPic(2, k)
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
                -- titleSize = G_tabTitleSize - 6
            elseif self.tabDisplayType == "useBigTabPic" then -- 使用好看的页签按钮图片(最大号)
                local picName,picNameDown = "tabBtnBig.png", "tabBtnBig_Selected.png"
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
                if #tabTb == 4 then
                    tabBtnItem:setScaleX(0.51)
                end
            elseif self.tabDisplayType and self.tabDisplayType== "ftyx" then
                local picName,picNameDown = "ac_ftyx_tab_1.png","ac_ftyx_tab_2.png"
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            elseif self.tabDisplayType and self.tabDisplayType== "openBox" then
                local picName,picNameDown = "ac_rank_tabBtnBig.png","ac_rank_tabBtnBig_Selected.png"
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            elseif params and params.tabPicType == 1 then
                if #tabTb == 2 then
                    tabBtnItem = CCMenuItemImage:create("kingBattle_btnTab1_1.png", "kingBattle_btnTab1_2.png","kingBattle_btnTab1_2.png")
                else
                    tabBtnItem = CCMenuItemImage:create("kingBattle_btnTab2_1.png", "kingBattle_btnTab2_2.png","kingBattle_btnTab2_2.png")
                end
            elseif params and self.tabDisplayType == "Christmas2023" then
                if #tabTb == 2 then
                    tabBtnItem = CCMenuItemImage:create("tabBtnChristmas_dark.png", "tabBtnChristmas_light.png","tabBtnChristmas_light.png")
                elseif #tabTb == 3 then
                    tabBtnItem = CCMenuItemImage:create("tabBtnChristmasM_dark.png", "tabBtnChristmasM_light.png","tabBtnChristmasM_light.png")
                end
            else
                local picName,picNameDown = self:getTabBtnPic(#tabTb, k)
                tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            end
            tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))

            local function tabClick(idx)
                self.oldSelectedTabIndex=self.selectedTabIndex
                self:tabClickColor(idx)
                return self:tabClick(idx)
            end
            tabBtnItem:registerScriptTapHandler(tabClick)

            local lb=GetTTFLabelWrap(v,G_getLS(titleSize,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(lb,1)
            lb:setTag(31)
            if k~=1 then
                lb:setColor(self:getTabLbColor(1))
            else
                lb:setColor(self:getTabLbColor(2))
            end
            if self.tabDisplayType == "worldCup22" then
                if k~=1 then
                    lb:setColor(self:getTabLbColor(3))
                else
                    lb:setColor(self:getTabLbColor(4))
                end
                lb:setScale(0.8)
                if #tabTb == 4 then
                    lb:setScaleX(1/0.75*0.8)
                end
            elseif self.tabDisplayType == "useBigTabPic" and #tabTb == 4 then
                lb:setScaleX(1/0.51)
            end

            if tabTb[1]==getlocal("ac_anniversary2_tab1") then
                lb:setScaleX(1/tabBtnItem:getScaleX())
                lb:setScaleY(1/tabBtnItem:getScaleY())
                lb:setScaleX(lb:getScaleX()/1.5)
                lb:setScaleY(lb:getScaleY()/1.5)
                lb:setPositionY(lb:getPositionY()-45)
            end
       
            local numHeight=25
            local iconWidth=36
            local iconHeight=36
            local newsNumLabel = GetTTFLabel("0",numHeight)
            newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
            newsNumLabel:setTag(11)
            --newsNumLabel:setColor(G_ColorRed) 
            local capInSet1 = CCRect(17, 17, 1, 1)
            local function touchClick()
            end
            local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
            if newsNumLabel:getContentSize().width+10>iconWidth then
                iconWidth=newsNumLabel:getContentSize().width+10
            end
            newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
            newsIcon:ignoreAnchorPointForPosition(false)
            --newsIcon:setAnchorPoint(CCPointMake(0,0.5))
            --newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width-40,tabBtnItem:getContentSize().height-25))
            newsIcon:setAnchorPoint(CCPointMake(1,0.5))
            newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15))
            newsIcon:addChild(newsNumLabel,1)
            newsNumLabel:setColor(G_ColorWhite)
            newsIcon:setTag(10)
            newsIcon:setVisible(false)
            tabBtnItem:addChild(newsIcon)
       
            local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png");
            tipSp:setAnchorPoint(CCPointMake(1,0.5))
            tipSp:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15));
            tipSp:setTag(101);
            tipSp:setVisible(false)
            tabBtnItem:addChild(tipSp)

            local newtipSp = CCSprite:createWithSpriteFrameName("newNumBg.png");
            newtipSp:setAnchorPoint(CCPointMake(1,0.5))
            newtipSp:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15));
            newtipSp:setTag(996996);
            newtipSp:setVisible(false)
            tabBtnItem:addChild(newtipSp)
      
            -- --local newsNumLabel = GetTTFLabel("0",30)
            -- local newsNumLabel=GetBMLabel(0,G_FontSrc,30)
            -- newsNumLabel:setAnchorPoint(ccp(1,1))
            -- newsNumLabel:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height))
            -- newsNumLabel:setVisible(false)
            -- --newsNumLabel:setColor(G_ColorRed)
            -- newsNumLabel:setTag(10)
            -- tabBtnItem:addChild(newsNumLabel)
            
            
            --local lockSp=CCSprite:createWithSpriteFrameName("LockIconCheckPoint.png")
            local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
            lockSp:setAnchorPoint(CCPointMake(0,0.5))
            lockSp:setPosition(ccp(10,tabBtnItem:getContentSize().height/2))
            lockSp:setScaleX(0.7)
            lockSp:setScaleY(0.7)
            tabBtnItem:addChild(lockSp,3)
            lockSp:setTag(30)
            lockSp:setVisible(false)
      
            self.allTabs[k]=tabBtnItem
            tabBtn:addChild(tabBtnItem)
            -- tabBtn:setTouchPriority(-(layerNum-1)*20-4)
            tabBtnItem:setTag(tabIndex)
            tabIndex=tabIndex+1
        end
    end
    if subTabTb~=nil then
        local subTabIndex=0
        local picName,picNameDown = G_getTabPicName(3)
        if params and self.tabDisplayType == "newBag" then
            picName,picNameDown = "newBag_tab1.png", "newBag_tab2.png"
        end
        for k,v in pairs(subTabTb) do
            local tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
            local function tabSubClick(idx)
                return self:tabSubClick(idx)
            end
            tabBtnItem:registerScriptTapHandler(tabSubClick)
            local lb=GetTTFLabelWrap(v,G_subTabTitleSize,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(lb)
            lb:setTag(32)
            self.allSubTabs[k]=tabBtnItem
            tabBtn:addChild(tabBtnItem)
            tabBtnItem:setTag(subTabIndex+10)
            subTabIndex=subTabIndex+1
        end
    end  
    tabBtn:setTouchPriority(-(layerNum-1)*20-(self.btnTouchNum or 4))
    tabBtn:setPosition(0,0)
    dialogBg:addChild(tabBtn,self.btnLayerNum or 1)

    self.specialTabBtn = tabBtn -- 用于修改触摸等级

   if newGuidMgr and newGuidMgr:isNewGuiding() then
        if self.tv~=nil then
            self.tv:setTableViewTouchPriority(100)
        end
   end
   --以下代码处理上下遮挡层
   local function forbidClick()
   
   end
   self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
   self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
   self.topforbidSp:setAnchorPoint(ccp(0,0))
   self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
   self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)
   self.bottomforbidSp:setAnchorPoint(ccp(0,0))
   local topY
   local topHeight
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     topY=tvY+self.tv:getViewSize().height
     topHeight=rect.height-topY
   else
     topHeight=0
     topY=0
   end
   self.topforbidSp:setContentSize(CCSize(rect.width,topHeight))
   self.topforbidSp:setPosition(0,topY)
   dialogBg:addChild(self.topforbidSp)

   dialogBg:addChild(self.bottomforbidSp)
   self.topforbidSp:setVisible(false)
   self.bottomforbidSp:setVisible(false)

   --以上代码处理上下遮挡层



   self.dialogLayer:addChild(dialogBg)
   --[[ -- 代码恢复 需要添加HeaderUpShape.jpg
   if G_isIphone5()==true then
        local spBg1 =CCSprite:createWithSpriteFrameName("HeaderUpShape.jpg");
        local spBg2 =CCSprite:createWithSpriteFrameName("HeaderUpShape.jpg");
        spBg1:setAnchorPoint(CCPointMake(0,0))
        spBg1:setFlipY(true)
        spBg2:setAnchorPoint(CCPointMake(0,1))
        spBg1:setPosition(ccp(0,-88));
        spBg2:setPosition(ccp(0,self.bgLayer:getContentSize().height+88));
        self.bgLayer:addChild(spBg1)
        self.bgLayer:addChild(spBg2)
  end]]
   -- 加载tableview数据，如果有开门动画，则放到动画之前加载
   
   self:loadingData()
   self:resetForbidLayer()

   self:show()

    G_BuglyLog("open " .. (titleStr or ""))

   return self.dialogLayer
end

--顶部和底部的遮挡层
function commonDialog:resetForbidLayer()
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     -- local topY=tvY+self.tv:getViewSize().height
     -- local topHeight=self.bgSize.height-topY
     -- self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
     -- self.topforbidSp:setPosition(0,topY)
     
     self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))
   end
end

function commonDialog:setIconTipVisibleByIdx(isVisible,idx)
    if self==nil then
        do
            return 
        end
    end
    local tabBtnItem = self.allTabs[idx]
    local temTabBtnItem=tolua.cast(tabBtnItem,"CCNode")
    if temTabBtnItem then
        local tipSp=temTabBtnItem:getChildByTag(101)
        if tipSp~=nil then
            if tipSp:isVisible()~=isVisible then
                tipSp:setVisible(isVisible)
            end
        end
    end
end

function commonDialog:setNewIconTipVisibleByIdx(isVisible,idx)
    if self==nil then
        do
            return 
        end
    end
    local tabBtnItem = self.allTabs[idx]
    local temTabBtnItem=tolua.cast(tabBtnItem,"CCNode")
    local tipSp=temTabBtnItem:getChildByTag(996996)
    if tipSp~=nil then
        if self.tabDisplayType == "useBigTabPic" and #self.allTabs == 4 then
            tipSp:setScaleX(1/0.51)
        end
        if tipSp:isVisible()~=isVisible then
            tipSp:setVisible(isVisible)
        end
    end
end

function commonDialog:setTipsVisibleByIdx(isVisible,idx,num)
    if self==nil then
        do
            return 
        end
    end
    local tabBtnItem = self.allTabs[idx]
    if tabBtnItem==nil then
      do return end
    end
    local temTabBtnItem=tolua.cast(tabBtnItem,"CCNode")
    if temTabBtnItem==nil then
      do return end
    end
    local tipSp=temTabBtnItem:getChildByTag(10)
    if tipSp~=nil then
    if tipSp:isVisible()~=isVisible then
          tipSp:setVisible(isVisible)
    end
    if tipSp:isVisible()==true then
      local tipNumLabel=tolua.cast(tipSp:getChildByTag(11),"CCLabelTTF")
        if tipNumLabel~=nil then
        if num and tipNumLabel:getString()~=tostring(num) then
          tipNumLabel:setString(num)
          local iconWidth=tipSp:getContentSize().width
          if tipNumLabel:getContentSize().width+10>iconWidth then
            iconWidth=tipNumLabel:getContentSize().width+10
          end
          tipSp:setContentSize(CCSizeMake(iconWidth,tipSp:getContentSize().height))
          tipNumLabel:setPosition(getCenterPoint(tipSp))
        end
        end
    end
    end
  --[[
    local tabBtnItem = self.allTabs[idx];
    local tipNumLabel=tolua.cast(tabBtnItem:getChildByTag(11),"CCLabelBMFont")
    if tipNumLabel~=nil then
    if num and tipNumLabel:getString()~=tostring(num) then
      tipNumLabel:setString(num)
    end
    if tipNumLabel:isVisible()~=isVisible then
          tipNumLabel:setVisible(isVisible)
    end
    end
  ]]
end

function commonDialog:setLockVisibleByIdx(isVisible,idx)
    if self==nil then
        do
            return
        end
    end
    local tabBtnItem = self.allTabs[idx]
    --local tipNumLabel=tolua.cast(tabBtnItem:getChildByTag(30),"CCLabelBMFont")
    if tabBtnItem:getChildByTag(30)~=nil then
        tabBtnItem:getChildByTag(30):setVisible(isVisible)
    end
end
function commonDialog:setTabBtnEffect(isEffect,idx)
    if self==nil then
        do
            return
        end
    end
    local tabBtnItem = self.allTabs[idx]
    local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
  if isEffect==true then
    local fadeOut=CCTintTo:create(0.5,255,97,0)
        local fadeIn=CCTintTo:create(0.5,255,255,255)
        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    local repeatForever=CCRepeatForever:create(seq)
    tabBtnLabel:runAction(repeatForever)
  else
    tabBtnLabel:stopAllActions()
    tabBtnLabel:setColor(self:getTabLbColor(2))
  end
end


function commonDialog:resetTab()


end
--用户处理特殊需求
function commonDialog:doUserHandler()

end

--设置dialogLayer触摸优先级
function commonDialog:setTouchPriority(p)
    self.dialogLayer:setTouchPriority(p)
end

function commonDialog:getDataByType()

end

function commonDialog:removeDoorSp()
    if self.doorLayer~= nil then
        --上半门向上移除屏幕
        local upDoorSp = tolua.cast(self.doorLayer:getChildByTag(1001),"CCSprite")
        if upDoorSp~=nil then
            -- 门把手
            local hander = tolua.cast(upDoorSp:getChildByTag(1003),"CCSprite")
            local function handerStopFunc()
                if hander then
                    hander:stopAllActions()
                end
            end
            -- local moveDelay = CCDelayTime:create(0.05)
            local callFunc = CCCallFunc:create(handerStopFunc)
            local moveToUp1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,G_VisibleSize.height-50))
            local moveToUp2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,G_VisibleSize.height+10))
            local acArr = CCArray:create()
            -- acArr:addObject(moveDelay)
            acArr:addObject(callFunc)
            acArr:addObject(moveToUp1)
            acArr:addObject(moveToUp2)
            local seq = CCSequence:create(acArr)
            upDoorSp:runAction(seq)
        end
        --下半门向下移除屏幕
        local downDoorSp = tolua.cast(self.doorLayer:getChildByTag(1002),"CCSprite")
        if downDoorSp~=nil then
            -- local moveDelay = CCDelayTime:create(0.05)
            local moveToDown1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,50))
            local moveToDown2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,20))
            -- local function removeDoorCall()
                -- self.doorLayer:setVisible(false)
                -- self.doorLayer:removeFromParentAndCleanup(true)
                -- self.doorLayer = nil
            -- end
            -- local removeDoorFunc = CCCallFunc:create(removeDoorCall)
            local acArr = CCArray:create()
            -- acArr:addObject(moveDelay)
            acArr:addObject(moveToDown1)
            acArr:addObject(moveToDown2)
            -- acArr:addObject(removeDoorFunc)
            local seq = CCSequence:create(acArr)
            downDoorSp:runAction(seq)
        end
    end
end

-- 旧逻辑打开commonDialog的子类，会隐藏掉mainUI，如果不需要此逻辑，可以在子类里面重写此方法，为空就行
function commonDialog:hideMainUI()
    if self and self.isCloseing==false then
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setHide()
            elseif sceneController.curIndex==1 then
                mainLandScene:setHide()
            elseif sceneController.curIndex==2 then
                worldScene:setHide()
            end
            mainUI:setHide()
            self:getDataByType() --只有Email使用这个方法
        end
    end
end

--显示面板,加效果 重写此方法，则moveTo完成后再加载数据
function commonDialog:show()
    
    -- self.bgLayer:setScaleY(100/self.bgLayer:getContentSize().height)
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        
        self:hideMainUI()

        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    -- local scaleTo = CCScaleTo:create(0.15,1,1)
    -- local seq = CCSequence:createWithTwoActions(scaleTo,callFunc)
    self.bgLayer:runAction(seq)
end

function commonDialog:initTableView()
    local hd= LuaEventHandler:createHandler(function(...) return self:eventHandler(...) end)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)
    self.bgLayer:addChild(tv)
end

function commonDialog:eventHandler()

end
function commonDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(2))

            if self.tabDisplayType == "worldCup22" then
                tabBtnLabel:setColor(self:getTabLbColor(4))
            end
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(1))
            if self.tabDisplayType == "worldCup22" then
                tabBtnLabel:setColor(self:getTabLbColor(3))
            end
         end
    end
end
function commonDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick,self.resetVolume)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx

         else
            v:setEnabled(true)
         end
    end

end

function commonDialog:tabSubClick(idx)
    PlayEffect(audioCfg.mouseClick,self.resetVolume)
    for k,v in pairs(self.allSubTabs) do
         if v:getTag()==idx+10 then
            v:setEnabled(false)
            self.selectedSubTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(32),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(2))
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(32),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(1))
         end
    end
end

function commonDialog:tick()

end

function commonDialog:fastTick()

end

function commonDialog:close(hasAnim)
    self:close2(hasAnim)
end

function commonDialog:close2(hasAnim)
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
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    if newGuidMgr then
        newGuidMgr:checkIfToNextWhenCloseDialog()
    end
    -- 引导下一步
    if(otherGuideMgr and otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==48)then
        otherGuideMgr:toNextStep()
    end
    
    if base.allShowedCommonDialog==0 and storyScene.isShowed==false and battleScene.isBattleing==false then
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

    self:realClose()
end
function commonDialog:realClose()
    self.hideTime=0
    self:doSendOnClose()
    self:dispose()
    base:removeFromNeedRefresh(self) --停止刷新
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
      self.dialogLayer:removeFromParentAndCleanup(true)
      self.dialogLayer=nil
    end
    
    self.bgLayer=nil
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    self.allSubTabs=nil
    self.bgSize=nil
    self.tv=nil
    self.selectedTabIndex=nil  --当前选中的tab
    self.selectedSubTabIndex=nil  --当前选中的Subtab
    self.isMoved=nil       --当前tableview是否被拖动了
    self.needExpandCellIndex=nil --当前需要展开的tableViewCell
    self.oldSelectedTabIndex=nil
    self.resetVolume = nil
    self:removeSpriteFrames()
    self:activityRemovePlist()
    self=nil 
end
function commonDialog:doSendOnClose()

end
function commonDialog:removeSpriteFrames()

end

function commonDialog:setDisplayOld(bool)
    if bool==true then
        if self.bgLayer then
            self.bgLayer:setVisible(true)
        end
    else
        if self.bgLayer then
            self.bgLayer:setVisible(false)
        end
    end
end


function commonDialog:setDisplay(bool)  
  
    if bool==true then
        if self.bgLayer then
            if self.hideTime then
                if self.hideTime <= 1 then
                    self.bgLayer:setVisible(true)
                end
                self.hideTime = self.hideTime - 1
            else
                self.bgLayer:setVisible(true)
            end
        end

    else
        if self.bgLayer then
            self.bgLayer:setVisible(false)
            if self.hideTime then
				self.hideTime = self.hideTime + 1
			end
        end
    end

end

function commonDialog:dispose()
    
end

-- 重写次方法，则在init的时候不加载数据
function commonDialog:loadingData()
    if self.useResetTabNew == 1 then
        self:resetTabNew()
    else
        self:resetTab()
    end
    self:doUserHandler()
    self:initTableView()
end

function commonDialog:resetTabNew()
    self.panelLineBg:setVisible(false)
    self.selectedTabIndex = 0

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    if self.specialTabBtn and G_isNull(self.specialTabBtn) == false then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    local tabNum = #self.allTabs
    local posXTb = G_getIconSequencePosx(2, (G_SW-20)/tabNum, G_SW/2, tabNum)
    for k,v in pairs(self.allTabs) do
        v:setPosition(posXTb[k], G_SH-v:getContentSize().height/2-83)
        if (k-1) == self.selectedTabIndex then
            v:setEnabled(false)
        end
    end
end

-- 是否需要添加开门动画
function commonDialog:needDoor()
    return false
end

--以后的活动通用这个底框，所以活动面板里要调用该方法 2016/3/16
function commonDialog:resetPanelLineBgForActivity(addNum,maxY,addLineY,lineHide)
  if maxY then
      maxY = maxY - 497-- 传进来的maxY是活动面板上的最大高度，这里转换成图片的最大y值
  end
  if self.panelLineBg then
     self.panelLineBg:setVisible(false)
  end
  -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  self.panelLineBg = CCSprite:create("boatImage/mainUi/activity/activeBg.jpg")
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 15))

  local addY = 15 + 495--图片大小为497
  for i=1,addNum do
    if maxY and addY > maxY then
      addY = maxY
    end
    local addSp = CCSprite:create("boatImage/mainUi/activity/activeBg.jpg")
    addSp:setAnchorPoint(ccp(0.5, 0))
    addSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,addY))
    self.bgLayer:addChild(addSp)
    if i == addNum and addLineY == nil and lineHide==nil then
      local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
      lineSp:setScale(addSp:getContentSize().width/lineSp:getContentSize().width)
      lineSp:setPosition(ccp(addSp:getContentSize().width/2,addSp:getContentSize().height))
      addSp:addChild(lineSp)
    end
    addY = addY + 495
  end
  self.bgLayer:addChild(self.panelLineBg)


  if addLineY ~= nil  and lineHide==nil then
    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale(self.bgLayer:getContentSize().width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,addLineY))
    self.bgLayer:addChild(lineSp)
  end
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

end

--设置活动背景，原来两种形式是，1背景图用多张拼接（拼接出有痕迹） 2背景图用一张大图（不同是配显示不一样）
--此方法使用单张背景图进行拉伸
--startY 从屏幕上边开始计算坐标 几种常用坐标，带tab按钮的是175
function commonDialog:showActivityBg(startY, imgSrc)
  if self.panelLineBg then
    self.panelLineBg:setVisible(false)
  end
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  if imgSrc~=nil then
    self.panelLineBg = CCSprite:create(imgSrc)
  else
    self.panelLineBg = CCSprite:create("boatImage/mainUi/activity/activeBgBig.jpg")
  end
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 15))
  self.panelLineBg:setScaleY((G_VisibleSizeHeight-startY)/self.panelLineBg:getContentSize().height)
  self.bgLayer:addChild(self.panelLineBg)
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
end

function commonDialog:initBg()
  -- body
end

function commonDialog:showCompleted( ... )
  -- body
end

-- 重置遮挡层位置，防止tableview点穿，需要在子类中调用，优先级默认为5，所有tableview的触摸级必须5以下，关闭按钮的触摸级必须5以上
function commonDialog:rePosForbid()
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0,self.tv:getPositionY()+self.tv:getViewSize().height)
    self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)

    self.bottomforbidSp:setAnchorPoint(ccp(0,1))
    self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bottomforbidSp:setPosition(0,self.tv:getPositionY())
    self.bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
end

function commonDialog:getTabBtnPic(tabNum,tabIdx,worldCup)
    local picName,picNameDown
    if tabNum>=4 then
        picName,picNameDown = G_getTabPicName(3)
    elseif tabNum==2 then
        picName,picNameDown = G_getTabPicName(1)
    else
        picName,picNameDown = G_getTabPicName(2)
    end
    return picName,picNameDown
end

function commonDialog:getTabLbColor(state) --1 未选中 2 选中
    local colorCfg = {
        Christmas2023={ccc3(139, 137, 148), G_ColorWhite}
    }
    if self.tabDisplayType and colorCfg[self.tabDisplayType] then
        return colorCfg[self.tabDisplayType][state]
    end
    if state == 1 then
        return G_tabTitleColorUnselected
    elseif state == 2 then
        return G_tabTitleColorSelected
    elseif state == 3 then
        return G_ColorWhite
    elseif state == 4 then
        return G_ColorBlack
    end
end

-- 检查是否可以刷新界面内容
function commonDialog:checkCanRefresh()
    if self.isCloseing == true then
        return false
    end
    if self.dialogLayer ~= nil and tolua.isnull(self.dialogLayer) == true then
        return false
    end
    return true
end

function commonDialog:setActivityKey(key)
    self.activityKey = key
end

function commonDialog:getActivityName()
    return self.activityKey 
end

function commonDialog:activityRemovePlist()
    if self:getActivityName() and activityAndNoteDialog2 then
        activityAndNoteDialog2:removeActivityPlist(self:getActivityName())
    end
end

-- 如果请求之前，注册了base:addTimeOutEvent(target)方法，则如果请求超时未返回，会调用对应target的方法
function commonDialog:timeOutCallBack()

end

function commonDialog:startForbidTouch(cb)
    if G_isNull(self.dialogLayer) == false then
        if G_isNull(self.forbidTouchLayer) == true then
            self.forbidTouchLayer = CCLayer:create()
            self.forbidTouchLayer:setContentSize(CCSizeMake(G_SW, G_SH))
            self.forbidTouchLayer:setAnchorPoint(ccp(0, 0))
            self.forbidTouchLayer:setPosition(0, 0)
            self.dialogLayer:addChild(self.forbidTouchLayer, 100)

            local function clickHandler()
                if cb ~= nil and type(cb) == "function" then
                    cb()
                    cb = nil
                end
            end

            local sp = G_addScale9Sp(self.forbidTouchLayer, ccp(0,0), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=3, layerNum=self.layerNum, touchNum=10, callFun=clickHandler})
            sp:setVisible(false)
        end
    end
end

function commonDialog:cancelForbidTouch()
    if G_isNull(self.forbidTouchLayer) == false then
        self.forbidTouchLayer:removeFromParentAndCleanup(true)
        self.forbidTouchLayer = nil
    end
end