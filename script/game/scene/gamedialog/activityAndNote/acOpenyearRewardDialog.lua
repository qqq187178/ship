acOpenyearRewardDialog=newSmallDialog:new()

function acOpenyearRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.isClick = true
	return nc
end

function acOpenyearRewardDialog:initOtherParams(params)
    self.type = params.type
end

function acOpenyearRewardDialog:initContent()
    self.bgLayer:setOpacity(100)
    self.closeBtnItem:setVisible(false)

	local fl = G_addSp(self.bgLayer,ccp(0,G_SH- 565),"ac_kndj_hdjl.png",{anchorCcp = ccp(0,0)})
    self.fl = fl
    local label1 = G_addWrapLb(fl,ccp(G_getW(fl) / 2,G_getH(fl) - 65),getlocal("activity_wheelFortune4_reward"),G_getLS(30,28),G_SW,{isBold = true,fColor =ccc3(255,235,156), anchorCcp = ccp(0.5,0.5),lbType = "center"})

    local function goBtnCallback(x,y)
        self:close()
    end
    local goBtn = G_addBtn(self.bgLayer,self.layerNum + 1,ccp(G_SW / 2,G_SH - 545),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",goBtnCallback,{anchorCcp = ccp(0.5,0.5),touchNum = 6})

    self:refreshRewardList()
end


function acOpenyearRewardDialog:refreshRewardList()

    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
    end

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(500,120))
    self.rewardLayer:setPosition(G_SW / 2,61)
    self.fl:addChild(self.rewardLayer)
  
    local itemW1 = 80
    local midW1 = 15
    local tb = self.dataTb
    local num  = SizeOfTable(tb)
    local width = num * itemW1 + ((num - 1) * midW1)
    self.rewardLayer:setAnchorPoint(ccp(0.5,0.5))
    self.rewardLayer:setContentSize(CCSizeMake(width,itemW1))
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,width/2,num)
    for k,v in pairs(tb) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(posXTb[k] - width / 2,41))
        self.rewardLayer:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end
end

function acOpenyearRewardDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




