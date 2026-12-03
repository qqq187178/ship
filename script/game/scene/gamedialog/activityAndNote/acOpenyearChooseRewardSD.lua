acOpenyearChooseRewardSD=newSmallDialog:new()

function acOpenyearChooseRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 571
    nc.dialogHeight = 361
    self.isClick = true
    self.selectedTabIndex = 0
    self.selSpArr = {}
	return nc
end

function acOpenyearChooseRewardSD:initContent()
    local tvpY = 110
	-- 页签按钮
    -- self.addTableViewForbidSp = true -- 增加屏蔽层
    -- self.tvForbidCfg = { {self.dialogHeight - 50, tvpY},8}
    local mainBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth / 2,self.dialogHeight - 250), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(541,163), {anchorCcp=ccp(0.5,0),childNum = 0})
   
    if self.dataTb.idx~=0 then
        local type = acOpenyearVoApi:getRechargeRecordType(self.dataTb.idx)
        self.selectedTabIndex = type
    end

    -- local flg = G_addSp(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 265),"ac_kndj_task_tkf1.png",{anchorCcp = ccp(0.5,0)})
    
	local text = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 70),"",22,self.dialogWidth,{anchorCcp = ccp(0.5,0.5), lbType = "center",lbTypeV = "center"})

    --选择奖励按钮
    local function chooseReward()
        if not self.isClick then
            return 
        end
        if self.selectedTabIndex == 0 then
            G_showTipsDialog(getlocal("ac_openyear2024_choose_RewardTips"))
            return 
        end
        self.isClick = false
        acOpenyearVoApi:setRechargeRecordState(self.dataTb.idx,self.selectedTabIndex)
        if self.dataTb.okCallBack then
            self.dataTb.okCallBack()
        end
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum + 1,ccp(self.dialogWidth / 2,50),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",chooseReward,{anchorCcp = ccp(0.5,0.5),touchNum = 30})
    
    self:refreshRewardList()
    self:refreshItem(self.selectedTabIndex)
end

function acOpenyearChooseRewardSD:refreshRewardList()
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
    end

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(538,160))
    self.rewardLayer:setPosition(10,self.dialogHeight - 265)
    self.bgLayer:addChild(self.rewardLayer)
  
    local itemW1 = 100
    local midW1 = 20
    local tb = acOpenyearVoApi:getChooseProp()
    local num  = SizeOfTable(tb)
    local width = G_getW(self.rewardLayer)
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,width/2,num)
    for k,v in pairs(tb) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(posXTb[k],110))
        self.rewardLayer:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(self.dataTb.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        local function callFun(p1,p2,idx)
            self.selectedTabIndex = idx
            self:refreshItem(idx)
        end

        local sp_sel = G_addSp(self.rewardLayer,ccp(posXTb[k],34.5),"newUI_check_1.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0.5,0.5),tag = k})
        self.selSpArr[k] = {sp_sel = sp_sel }

        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end
end

function acOpenyearChooseRewardSD:refreshItem(idx)
    for k,v in pairs(self.selSpArr) do
        if k == idx then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newUI_check_2.png")
            v.sp_sel:setDisplayFrame(frame)
        else
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newUI_check_1.png")
            v.sp_sel:setDisplayFrame(frame)
        end
    end
end

function acOpenyearChooseRewardSD:dispose()
   
end




