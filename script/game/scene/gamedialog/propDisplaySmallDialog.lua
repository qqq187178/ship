propDisplaySmallDialog=smallDialog:new()

function propDisplaySmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    G_ap("public/armyUniform/armyUniformImage")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")

    G_ap("public/dockRefit/dockRefitImage2")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

-- rewardList  列表信息
function propDisplaySmallDialog:init(bgSrc,size,tmpFunc,istouch,isuseami,layerNum,reward1,title,desStr,btnTb,closeCallBack)
    
    -- self.isTouch=istouch
    self.isUseAmi=isuseami
    self.rewardList1=reward1
    -- self.rewardList2=reward2
    self.layerNum=layerNum

    bgSrc = "newUI_bkg2.png"

    local function tmpFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(266, 60, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)




    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end 
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(22,20)
    local titleLb=GetTTFLabelWrap(title,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    -- titleLb:setColor(G_ColorYellowPro)
    
    -- G_addSp(self.bgLayer, ccp(self.bgSize.width*0.5, self.bgSize.height-60), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})

    local strSize2 = G_getLS(20,16)

    local desc = GetTTFLabelWrap(desStr,strSize2+2,CCSizeMake(dialogBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    desc:setAnchorPoint(ccp(0,1))
    desc:setPosition(20,dialogBg:getContentSize().height-56)
    dialogBg:addChild(desc,2)

    local blackBgPosY = 20
    if btnTb and SizeOfTable(btnTb)>0 then
        blackBgPosY = 100
    end
    local blackBgHeight = desc:getPositionY()-10-desc:getContentSize().height-blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSize(self.bgSize.width-16,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-6,blackBg:getContentSize().height-10),nil)
    self.tv1:setPosition(ccp(3,5))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(layerNum-1)*20-3)
    blackBg:addChild(self.tv1,1)

    if btnTb then
        if SizeOfTable(btnTb)==1 then
        	local function touchItem(tag,object)
                if btnTb[1].callback then
                    btnTb[1].callback(tag)
                end
                self:close()

        	end
    		local menuItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",touchItem,btnTb[1].tag,btnTb[1].name,strSize2)
    		menuItem:setEnabled(true);
    		local menu=CCMenu:createWithItem(menuItem);
    		menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    		menu:setTouchPriority(-(self.layerNum-1)*20-5);
    		self.bgLayer:addChild(menu,3)
        else
        	for k,v in pairs(btnTb) do
        		local function touchItem(tag,object)
    	            self:close()
    	            v.callback(tag,object)
    	    	end
                local pic="newUI_btn5.png"
                if k==2 then
                    pic="newUI_btn4.png"
                end
        		local menuItem=GetButtonItem(pic,pic,pic,touchItem,v.tag,v.name,strSize2)
    			menuItem:setEnabled(true);
    			local menu=CCMenu:createWithItem(menuItem);
    			menu:setPosition(ccp(self.bgLayer:getContentSize().width/4*(2*k-1),50))
    			menu:setTouchPriority(-(self.layerNum-1)*20-5);
    			self.bgLayer:addChild(menu,3)
        	end
        end
    end

    local function forbidClick()
    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    self.topforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0,blackBg:getPositionY()+blackBg:getContentSize().height)


    self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    self.bottomforbidSp:setContentSize(CCSize(self.bgSize.width,G_VisibleSizeHeight))
    self.bottomforbidSp:setAnchorPoint(ccp(0,1))
    self.bottomforbidSp:setPosition(0,blackBgPosY)
    dialogBg:addChild(self.topforbidSp)
    dialogBg:addChild(self.bottomforbidSp)
    self.bottomforbidSp:setVisible(false)
    self.topforbidSp:setVisible(false)

    self:show()

    
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            if closeCallBack then
                closeCallBack()
            end
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function propDisplaySmallDialog:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.rewardList1)/2)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        self.cellHight = 120
        tmpSize = CCSizeMake(self.bgLayer:getContentSize().width - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function showInfo()
            if self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                return true
            end
            return false
        end

        local iconWidth = 90
        for i=1,2 do
            local numIndex = idx*2+i
            if self.rewardList1[numIndex] then
                local addH = (i-1)*265
                -- G_dayin(self.rewardList1[numIndex])
                local icon,iconScale = G_getItemIcon(self.rewardList1[numIndex],iconWidth,true,self.layerNum,showInfo,nil,nil,nil,nil,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(10+addH+iconWidth/2,self.cellHight/2)
                cell:addChild(icon)

                local numStr = self.rewardList1[numIndex].num
                numStr = FormatNumber(numStr)
                local numLabel=GetTTFLabelWrap("x"..numStr,G_t11,CCSizeMake(90,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(G_getPx(icon) + G_getW(icon,true) / 2-5,G_getPy(icon) - G_getH(icon,true) / 2 + 2)
                cell:addChild(numLabel,1)

                local nameLbX = icon:getPositionX() + (iconWidth/2) + 10
                local name = GetTTFLabelWrap(self.rewardList1[numIndex].name,strSize2,CCSizeMake(155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                name:setAnchorPoint(ccp(0,0.5))
                name:setPosition(nameLbX,icon:getPositionY())
                cell:addChild(name)
                -- local numLb = GetTTFLabel("x"..FormatNumber(self.rewardList1[numIndex].num),G_getLS(22,18))
                -- numLb:setAnchorPoint(ccp(0,1))
                -- numLb:setPosition(nameLbX, self.cellHight/2-15)
                -- cell:addChild(numLb)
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

function propDisplaySmallDialog:dispose()
    self.rewardList1=nil
    G_rp("public/armyUniform/armyUniformImage")
    G_rp("public/dockRefit/dockRefitImage2")
end

