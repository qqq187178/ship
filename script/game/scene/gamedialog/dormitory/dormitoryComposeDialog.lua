dormitoryComposeDialog = smallDialog:new()

function dormitoryComposeDialog:new(fid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.fid = fid
    
    return nc
end

function dormitoryComposeDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_sphc"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-24)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("dormitory_cha.png","dormitory_cha.png","dormitory_cha.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(0,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0,1),childNum=0})
    
    self.rewardNode = CCNode:create()
    self.rewardNode:setPosition(0,0)
    self.rewardNode:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(self.rewardNode)
    local frag = {dmt={}}
    frag.dmt["f"..RemoveFirstChar(self.fid)] = 1
    G_addItem(self.bgLayer,self.layerNum,ccp(50,430),80,FormatItem(frag)[1],{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.bgLayer,ccp(130,430),getlocal(FormatItem(frag)[1].desc,FormatItem(frag)[1].descParam),G_getLS(20,16),300,{anchorCcp=ccp(0,0.5)})

    local have = dormitoryVoApi:getFragNum(self.fid)
    local fcfg = dormitoryVoApi:getFragCfg(self.fid)
    local need = fcfg.need
    self.numLb = G_addLb(self.bgLayer,ccp(270,360),have.."/"..need,18,{anchorCcp=ccp(0.5,0.5),fColor=have >= need and G_ColorGreenNew or G_ColorRed})

    local combound = function()
        if have < need then
            G_showTipsDialog(getlocal("backstage9033"))
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                local have = dormitoryVoApi:getFragNum(self.fid)
                local fcfg = dormitoryVoApi:getFragCfg(self.fid)
                local need = fcfg.need
                self.numLb:setString(have.."/"..need)
                self.numLb:setColor(have >= need and G_ColorGreenNew or G_ColorRed)
                self.slider:setMaximumValue(dormitoryVoApi:getFragNum(self.fid));
                self.acDialog:changeTab()
                self.resolveNum = 1

                for k,v in pairs(self.rewards) do
                    self.rewardLbList[k]:setString(""..v.num * self.resolveNum)
                end
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                self.fjNumLb:setString(""..self.resolveNum)
            end
        end
        socketHelper:dormitory_compound(self.fid,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,320),getlocal("alienWeapon_compose"),"newUI_btn4.png","newUI_btn4.png",combound,{anchorCcp=ccp(0.5,0.5)})
    
    self.rewards = FormatItem(fcfg.resolve)
    self.resolveNum = 1

    local startX = 120
    self.rewardLbList = {}
    for k,v in pairs(self.rewards) do
        G_addItem(self.rewardNode,self.layerNum,ccp(startX+100*k,150),80,v,{anchorCcp=ccp(0.5,0.5)})
        self.rewardLbList[k] = G_addLb(self.rewardNode,ccp(startX+100*k+20,120),""..v.num * self.resolveNum,18,{anchorCcp=ccp(0.5,0.5)})
    end
    local sliderTouch = function(handler,object)
        self.resolveNum = math.floor(object:getValue())
        self.fjNumLb:setString(""..self.resolveNum)

        for k,v in pairs(self.rewards) do
            self.rewardLbList[k]:setString(""..v.num * self.resolveNum)
        end
    end

    self.fjNumLb = G_addLb(self.bgLayer,ccp(270,260),""..self.resolveNum,18,{anchorCcp=ccp(0.5,0.5)})
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    self.slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    self.slider:setTouchPriority(-(layerNum-1)*20-5);
    self.slider:setPosition(270,220)
    self.slider:setAnchorPoint(ccp(0.5,0.5))
    self.slider:setIsSallow(true);
    self.slider:setMinimumValue(1);
    self.slider:setMaximumValue(dormitoryVoApi:getFragNum(self.fid));
    self.bgLayer:addChild(self.slider)

    local resolveCb = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                self.slider:setMaximumValue(dormitoryVoApi:getFragNum(self.fid));
                self.resolveNum = 1

                for k,v in pairs(self.rewards) do
                    self.rewardLbList[k]:setString(""..v.num)
                end
                local have = dormitoryVoApi:getFragNum(self.fid)
                local fcfg = dormitoryVoApi:getFragCfg(self.fid)
                local need = fcfg.need
                self.numLb:setString(have.."/"..need)
                self.numLb:setColor(have >= need and G_ColorGreenNew or G_ColorRed)
                self.acDialog:changeTab()
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                self.fjNumLb:setString(""..self.resolveNum)
            end
        end
        socketHelper:dormitory_fresolve(self.fid,self.resolveNum,cb)
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("decompose"),"newUI_btn4.png","newUI_btn4.png",resolveCb,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end