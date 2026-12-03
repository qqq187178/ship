dormitorySelectCostDialog = smallDialog:new()

function dormitorySelectCostDialog:new(fid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.fid = fid

    return nc
end

function dormitorySelectCostDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_furniture"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    self.sel1 = 0
    self.sel2 = 6
    self.sel3 = 0

    self.list = dormitoryVoApi:getFurnToCost(self.sel1,self.sel3,self.fid)

    local idTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
    local typeList = dormitoryVoApi:getCanChooseTypeList(0)
    local cb1 = function(selectIdx)
        self.sel1 = selectIdx - 1
        self.list = dormitoryVoApi:getFurnToCost(self.sel1,self.sel3,self.fid)
        G_dayin(self.list)
        self.tv:reloadData()
    end
    G_createComboBoxBtn("",typeList,cb1,self.layerNum,1,idTb,190,false,1,1,{pos={70,self.bgSize.height-100},parent=self.bgLayer,showProNum=2})

    local styleList = dormitoryVoApi:getCanChooseStyleList()
    local cb3 = function(selectIdx)
        self.sel3 = selectIdx - 1
        self.list = dormitoryVoApi:getFurnToCost(self.sel1,self.sel3,self.fid)
        self.tv:reloadData()
    end
    G_createComboBoxBtn("",styleList,cb3,self.layerNum,1,idTb,190,false,1,1,{pos={300,self.bgSize.height-100},parent=self.bgLayer,showProNum=2})

    self.checkedList = {false}
    self.selectedNum = 0
    self.ypNum = 0

    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLen = function()
        return math.ceil(#self.list/4)
    end
    
    G_addScale9Sp(self.bgLayer,ccp(20,110),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(500,self.bgSize.height-230),{anchorCcp=ccp(0,0)})
    self.tv = G_addTv(self.bgLayer,ccp(20,110),self.layerNum,CCSizeMake(500,self.bgSize.height-250),callFunc,callFun2,130,1,{anchorCcp=ccp(0,0),getLenFun=getLen})

    local confirm = function()
        self.acDialog.ypNum = self.ypNum
        self.acDialog.selected = self.selectedNum
        self.acDialog.selectedTb = {}
        for k,v in pairs(self.checkedList) do
            if v == true then
                table.insert(self.acDialog.selectedTb,self.list[k].id)
            end
        end
        self.acDialog.otherNumLb:setString(self.ypNum + self.selectedNum.."/"..dormitoryVoApi:getNeedOther(self.fid))
        self.acDialog.have,self.acDialog.need = dormitoryVoApi:getSelfAndNeed(self.fid,self.acDialog.selectedTb)
        self.acDialog.selfNumLb:setString(self.acDialog.have.."/"..self.acDialog.need)
        self.acDialog.selfNumLb:setColor(self.acDialog.have >= self.acDialog.need and G_PropertyColor18 or G_ColorRed)
        if self.ypNum + self.selectedNum >= dormitoryVoApi:getNeedOther(self.fid) then
            self.acDialog.otherNumLb:setColor(G_ColorGreenNew)
        end
        self:close()
    end

    self.numLb = G_addLb(self.bgLayer,ccp(280,85),(self.ypNum + self.selectedNum).."/"..dormitoryVoApi:getNeedOther(self.fid),18,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorRed})

    G_addBtn(self.bgLayer,self.layerNum,ccp(280,40),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",confirm,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function dormitorySelectCostDialog:tvHandler(cell,idx,cellH)
    for i=1,4,1 do
        if idx*4+i == 1 and dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId()) and dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId())>0 then
            local ypItem = FormatItem({dmt={{p23=1,index=1}}})[1]
            G_addItem(cell,self.layerNum,ccp(110*i-20,75),100,ypItem,{anchorCcp=ccp(0.5,0.5)})
            G_addSp(cell,ccp(110*i-20,15),"dormitory_numDi.png",{anchorCcp=ccp(0.5,0.5),scaleX=4,scaleY=1.3})
            self.ypLb = G_addLb(cell,ccp(110*i-20,15),self.ypNum.."/"..FormatNumber(dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId())),16,{anchorCcp=ccp(0.5,0.5)})
            local plus = function()
                if self.selectedNum + self.ypNum >= dormitoryVoApi:getNeedOther(self.acDialog.fid) or self.ypNum >= dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId()) then
                    G_showTipsDialog(getlocal("dormitory_xztpclydsx"))
                    do return end
                end
                self.ypNum = self.ypNum+1
                self.ypLb:setString(self.ypNum.."/"..dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId()))
                self.numLb:setString((self.ypNum + self.selectedNum).."/"..dormitoryVoApi:getNeedOther(self.fid))
                self.numLb:setColor(self.ypNum + self.selectedNum >= dormitoryVoApi:getNeedOther(self.fid) and G_ColorGreenNew or G_ColorRed)
                
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
            local min = function()
                if self.ypNum == 0 then
                    do return end
                end
                self.ypNum = self.ypNum-1
                self.ypLb:setString(self.ypNum.."/"..dormitoryVoApi:getPropNum(dormitoryVoApi:getRedYpId()))
                self.numLb:setString((self.ypNum + self.selectedNum).."/"..dormitoryVoApi:getNeedOther(self.fid))
                self.numLb:setColor(self.ypNum + self.selectedNum >= dormitoryVoApi:getNeedOther(self.fid) and G_ColorGreenNew or G_ColorRed)
                
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
            G_addBtn(cell,self.layerNum,ccp(110*i-65,15),"","dormitory_minusBtn.png","dormitory_minusBtn.png",min,{anchorCcp=ccp(0.5,0.5),scale=0.8})
            G_addBtn(cell,self.layerNum,ccp(110*i+25,15),"","dormitory_addBtn.png","dormitory_addBtn.png",plus,{anchorCcp=ccp(0.5,0.5),scale=0.8})
        else
            local furn = self.list[idx*4+i]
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
                    local vo = furn
                    -- local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)
                    -- if cfg.quality == 6 then
                    --     height = 780
                    -- end
                    dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self,furn.id,7,nil,nil)
                end
            end
            local pic = dormitoryVoApi:getFurnWhenSelect(furn.id,cb)
            pic:setPosition(110*i-20,75)
            pic:setAnchorPoint(ccp(0.5,0.5))
            pic:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(pic)
            local checkCb = function()
                if self.checkedList[idx*4+i] == true then
                    self.checkedList[idx*4+i] = false
                    self.selectedNum = self.selectedNum-1
                else
                    if self.selectedNum + self.ypNum >= dormitoryVoApi:getNeedOther(self.fid) then
                        G_showTipsDialog(getlocal("dormitory_xztpclydsx"))
                        do return end
                    end
                    self.checkedList[idx*4+i] = true
                    self.selectedNum = self.selectedNum+1
                end
                self.numLb:setString((self.ypNum + self.selectedNum).."/"..dormitoryVoApi:getNeedOther(self.fid))
                self.numLb:setColor(self.ypNum + self.selectedNum >= dormitoryVoApi:getNeedOther(self.fid) and G_ColorGreenNew or G_ColorRed)
                
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
            G_addSp(cell,ccp(110*i+10,45),"dormitory_check.png",{anchorCcp=ccp(0.5,0.5),scale=0.65})
            local checked = G_addSp(cell,ccp(110*i+10,45),"dormitory_checked.png",{anchorCcp=ccp(0.5,0.5),scale=0.65})
            local checkBtn,checkMenu = G_addBtn(cell,self.layerNum,ccp(110*i+10,45),"","dormitory_check.png","dormitory_check.png",checkCb,{anchorCcp=ccp(0.5,0.5),scale=0.65})
            checkMenu:setOpacity(0.1)
            checkMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            table.insert(self.checkedList,false)
            checked:setVisible(self.checkedList[idx*4+i] == true and true or false)
        end
    end
end