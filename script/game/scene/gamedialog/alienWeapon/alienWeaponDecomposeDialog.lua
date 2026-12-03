--异星武器分解小面板
alienWeaponDecomposeDialog=smallDialog:new()

function alienWeaponDecomposeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=540
    self.dialogWidth=540
    self.parent=nil
    self.weaponID = nil
    return nc
end

function alienWeaponDecomposeDialog:init(weaponID,layerNum,parent)
    self.weaponID = weaponID
	self.layerNum=layerNum
    self.parent=parent

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    
    local products=alienWeaponVoApi:getWeaponDeComposeProducts(weaponID)
    if products then
        products = FormatItem(products)
    end

    -- for i=1,100 do
    --     table.insert(products, products[1])
    -- end

    local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
	dialogBg:addChild(self.closeBtn)
    
    local titleStr=getlocal("alienWeapon_wDeCompose")
    local titleLb=GetTTFLabel(titleStr,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    local sp1=G_addScale9Sp(dialogBg, ccp(10, 110), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, self.dialogHeight-180), {anchorCcp=ccp(0,0), childNum=1} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("accessory_sell_desc"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    if products ~= nil then

        local len = SizeOfTable(products)
        local rewardTv
        local function eventHandler(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then     
                return 1
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(G_getW(sp1), math.ceil(len/4)*100)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellH=math.ceil(len/5)*100

                for i=1,len do
                    local sx=60+(i-1)%5*100
                    local sy=cellH-math.ceil(i/5)*100+100

                    local item = products[i]
                    local function showInfo( ... )
                        if rewardTv and rewardTv:getScrollEnable()==true and rewardTv:getIsScrolled()==true then
                            return false
                        end
                        return true
                    end
                    local icon = G_getItemIcon(item,80,true,layerNum,showInfo)
                    icon:setAnchorPoint(ccp(0.5,1))
                    icon:setPosition(sx, sy)
                    icon:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(icon,1)

                    local numLable = GetTTFLabel("x"..FormatNumber(item.num),20)
                    numLable:setAnchorPoint(ccp(1,0))
                    numLable:setPosition(sx+40-5, sy-80+5)
                    cell:addChild(numLable, 2)
                end
                return cell
            elseif fn=="ccTouchBegan" then
                isTvMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isTvMoved=true
            elseif fn=="ccTouchEnded"  then
               
            end
        end
        local function tvCallBack( ... )
            return eventHandler(...)
        end

        local hd= LuaEventHandler:createHandler(tvCallBack)
        rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(sp1), G_getH(sp1)-40),nil)--4是上下间隔
        rewardTv:setPosition(0,5)
        if len > 5 then
            rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        end
        sp1:addChild(rewardTv,4)
        rewardTv:setMaxDisToBottomOrTop(70)

    end

    local function onClickCancel()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local cancelItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickCancel,2,getlocal("cancel"),22)
    local cancelBtn=CCMenu:createWithItem(cancelItem);
    cancelBtn:setPosition(ccp(size.width-120,60))
    cancelBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancelBtn)

    local function onClickSell()
        PlayEffect(audioCfg.mouseClick)
        local function onConfirm()
            self:deCompose()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_wDeCompose_tip"),nil,self.layerNum+1)
    end
    self.confirmItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClickSell,2,getlocal("confirm"),22)
    local confirmBtn=CCMenu:createWithItem(self.confirmItem);
    confirmBtn:setPosition(ccp(120,60))
    confirmBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(confirmBtn)

        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienWeaponDecomposeDialog:deCompose()
    local function afterDeCompose()
        if(self.parent~=nil and self.parent.close)then
            self.parent:close()
        end
        self:close()
    end
    alienWeaponVoApi:weaponDeCompose(self.weaponID,afterDeCompose)
end

function alienWeaponDecomposeDialog:dispose()
    self.dialogHeight=nil
    self.dialogWidth=nil
    self.parent=nil
    self.weaponID = nil
end