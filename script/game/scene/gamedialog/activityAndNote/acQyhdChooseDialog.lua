acQyhdChooseDialog = smallDialog:new()

function acQyhdChooseDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acQyhdChooseDialog:init(layerNum, dialogSize, acDialog, rpY)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acQyhdVoApi:getAcVo()
    local cfg = acQyhdVoApi:getCfg()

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
            print(self.tv:getRecordPoint().y)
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
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,-G_SH/2))
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,G_SH/2))
    touchDialogBg2:setAnchorPoint(ccp(0.5,1))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("ac_qyhd_xzjl"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    self.selectedTb = {{},{},{},{}}

    local callFun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local callFun3 = function(idx)
        local pool = FormatItem(cfg["p"..(idx+1)])
        return math.ceil(#pool/4)*160+50
    end
    self.tv = G_addTv(self.bgLayer,ccp(0,80),self.layerNum,CCSizeMake(self.bgSize.width,self.bgSize.height-130),callFun,callFun2,170,4,{anchorCcp=ccp(0,0),getCellHFun=callFun3})
    self.tv:recoverToRecordPoint(CCPointMake(0,rpY))
    local saveCb = function()
        local cb = function(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qyhd then
                acQyhdVoApi:updateData(sData.data.qyhd)
                acDialog:refreshReward()
                self:close()
            end
        end
        local realTb = {{},{},{},{}}
        for k,v in pairs(self.selectedTb) do
            for kk,vv in pairs(v) do
                if vv then
                    table.insert(realTb[k],kk)
                    G_dadian2("ac_qyhd_choose_"..k.."_"..kk,1)
                end
            end
            if #realTb[k] < cfg.chooseNums[k] then
                for i=#realTb[k]+1,cfg.chooseNums[k],1 do
                    table.insert(realTb[k],0)
                end
            end
        end
        socketHelper:qyhd_choose(cb,realTb)
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(self.bgSize.width/2,40),getlocal("collect_border_save"),"newUI_btn1.png","newUI_btn1.png",saveCb,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function acQyhdChooseDialog:tvHandler(cell,idx,cellH)
    local vo = acQyhdVoApi:getAcVo()
    local cfg = acQyhdVoApi:getCfg()
    local curSelect = 0
    G_addSp(cell,ccp(self.bgSize.width/2,cellH-25),"ac_qyhd_rewardTitle"..(idx+1)..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(cell,ccp(self.bgSize.width/2,cellH-25),getlocal("ac_qyhd_priceTitle"..(idx+1)),G_getLS(20,16),300,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    local canChooseLb = G_addWrapLb(cell,ccp(self.bgSize.width-10,cellH-35),getlocal("ac_qyhd_canchoose",{0,cfg.chooseNums[idx+1]}),G_getLS(18,14),70,{anchorCcp=ccp(1,0.5),lbType="center"})

    local pool = FormatItem(cfg["p"..(idx+1)],nil,true)
    for k,v in pairs(pool) do
        local posX = 80+((k-1)%4)*120
        local initY = cellH-100
        local posY = initY-math.floor((k-1)/4)*160
        G_addItem(cell,self.layerNum,ccp(posX,posY),100,v,{anchorCcp=ccp(0.5,0.5),childNum=1,isShowNum=true})
        local selected = false
        if vo and vo.selected[idx+1] then
            for kk,vv in pairs(vo.selected[idx+1]) do
                if vv == k then
                    selected = true
                    curSelect = curSelect+1
                    break
                end
            end
        end
        self.selectedTb[idx+1][k] = selected
        local check = G_addSp(cell,ccp(posX,posY-70),"newUI_check_2.png",{anchorCcp=ccp(0.5,0.5),childNum = 3})
        check:setVisible(selected)
        local select = function()
            if selected then
                selected = false
                curSelect = curSelect - 1
            else
                if curSelect < cfg.chooseNums[idx+1] then
                    selected = true
                    curSelect = curSelect + 1
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qyhd_kxjlydsx"),28)
                end
            end
            check:setVisible(selected)
            self.selectedTb[idx+1][k] = selected
            canChooseLb:setString(getlocal("ac_qyhd_canchoose",{curSelect,cfg.chooseNums[idx+1]}))
        end
        G_addBtn(cell,self.layerNum,ccp(posX,posY-70),"","newUI_check_1.png","newUI_check_1.png",select,{anchorCcp=ccp(0.5,0.5),childNum=2})
        
    end
    canChooseLb:setString(getlocal("ac_qyhd_canchoose",{curSelect,cfg.chooseNums[idx+1]}))
end