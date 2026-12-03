dormitorySelectPutDialog = smallDialog:new()

function dormitorySelectPutDialog:new(type,rid,pos)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type = type

    self.rid = rid
    self.pos = pos

    return nc
end

function dormitorySelectPutDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_furniture"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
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

    self.sel1 = 0
    self.sel2 = 0
    self.sel3 = 0
    if self.type ~= 0 then
        self.sel1 = self.type
    end

    local idTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
    self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)

    local typeList,realList = dormitoryVoApi:getCanChooseTypeList(self.type)
    local cb1 = function(selectIdx)
        self.sel1 = selectIdx - 1
        if self.sel1 ~= 0 then
            self.sel1 = realList[self.sel1]
        end
        if self.type ~= 0 then
            self.sel1 = self.type
        end
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)
        self.tv:reloadData()
        self.noDataLb:setVisible(#self.list == 0)
    end
    G_createComboBoxBtn("",typeList,cb1,self.layerNum,1,idTb,150,false,1,1,{pos={70,self.bgSize.height-90},parent=self.bgLayer,showProNum=2})

    local qualityList = dormitoryVoApi:getCanChooseQualityList()
    local cb2 = function(selectIdx)
        self.sel2 = selectIdx - 1
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3)
        self.tv:reloadData()
        self.noDataLb:setVisible(#self.list == 0)
    end
    G_createComboBoxBtn("",qualityList,cb2,self.layerNum,1,idTb,150,false,1,1,{pos={250,self.bgSize.height-90},parent=self.bgLayer,showProNum=2})
    
    local styleList = dormitoryVoApi:getCanChooseStyleList()
    local cb3 = function(selectIdx)
        self.sel3 = selectIdx - 1
        self.list = dormitoryVoApi:getScreenedFurn(self.sel1,self.sel2,self.sel3,puted)
        self.tv:reloadData()
        self.noDataLb:setVisible(#self.list == 0)
    end
    G_createComboBoxBtn("",styleList,cb3,self.layerNum,1,idTb,150,false,1,1,{pos={430,self.bgSize.height-90},parent=self.bgLayer,showProNum=2})


    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLen = function()
        return math.ceil(#self.list/5)
    end
    
    self.tv = G_addTv(self.bgLayer,ccp(20,20),self.layerNum,CCSizeMake(600,self.bgSize.height-150),callFunc,callFun2,110,1,{anchorCcp=ccp(0,0),getLenFun=getLen})

    self.noDataLb = G_addLb(self.bgLayer,ccp(320,320),getlocal("dormitory_wgljj"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    self.noDataLb:setVisible(#self.list == 0)
    return self.dialogLayer
end

function dormitorySelectPutDialog:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        local furn = self.list[idx*5+i]
        if furn == nil then
            break
        end
        local cb = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local height = 420
                local vo = dormitoryVoApi:getFurnVoById(furn.id)
                local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)
                if cfg.quality == 6 then
                    height = 780
                end
                local source = 6
                if dormitoryVoApi:getFurnVoById(furn.id).isUsed == true then
                    source = 5
                end
                dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self,furn.id,source,self.rid,self.pos)
            end
        end
        local pic = dormitoryVoApi:getFurnWhenSelect(furn.id,cb)
        pic:setPosition(110*i-20,55)
        pic:setAnchorPoint(ccp(0.5,0.5))
        pic:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(pic)
    end
end