acDdpResultDialog=newSmallDialog:new()

function acDdpResultDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acDdpResultDialog:initOtherParams(params)
    self.score = params.score
    self.epoint = params.epoint
    self.isQM = params.isQM
end

function acDdpResultDialog:initContent()
    self.bgLayer:setOpacity(100)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local reawrdLayer = CCLayer:create()
    reawrdLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(reawrdLayer,2)
    self.reawrdLayer = reawrdLayer

    local bg = G_addSp_noPlist(self.bgLayer, "public/acDdp/ac_ddp_ljdf.png", ccp(G_SW /2,G_SH-280), {anchorCcp=ccp(0.5,1), childNum=1})
    local label1 = G_addLb(bg,ccp(G_getW(bg) / 2,G_getH(bg) - 88),getlocal("ac_ddp_result_title1"),G_getLS(26,22),{anchorCcp = ccp(0.5,0.5)})
    
    G_addOneEff(bg,ccp(318.7,135), 10, "ac_ddp_eff_jschx_", {childNum = 2,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5)})

    --积分
    local score = self.score
    if self.epoint and self.epoint > 0 then
        score = score .. " + " .. self.epoint
    end
    local score1 = G_addLb(bg,ccp(G_getW(bg) / 2,G_getPy(label1) - 90 ),score,G_getLS(45,45),{fColor = ccc3(255,255,150),anchorCcp = ccp(0.5,0.5)})
    
    
    local bg2 = G_addSp_noPlist(self.bgLayer, "public/acDdp/ac_ddp_qmjl.png", ccp(G_SW /2,G_SH-510), {anchorCcp=ccp(0.5,1), childNum=1})
    local label2 = G_addLb(bg2,ccp(G_getW(bg2) / 2,G_getH(bg2) - 34),getlocal("ac_ddp_result_title2"),G_getLS(26,22),{anchorCcp = ccp(0.5,0.5)})
    bg2:setVisible(false)

    if self.isQM then
        bg2:setVisible(true)
        G_addOneEff(bg2,ccp(G_getW(bg2) /2 ,0), 10, "ac_ddp_eff_jscx_", {scale = 2,childNum = 2,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0)})
        local Ereward = acDdpVoApi:getAcCfg("Ereward")
        local data = FormatItem(Ereward, nil, true)
        self:showRewardList(bg2,data)
    end
end

function acDdpResultDialog:showRewardList(parent,dataTb)
    local width = 80
    local offsetX = 148
    local midX = 27.5
    local mH = G_getH(parent)
    local x, y 
    for index, value in pairs(dataTb) do
        local icon,iconScale = G_getItemIcon(value,width,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        local j = index
        if index > 5 then
            j = index % 5
        end
        if j == 0 then
            j = 5
        end
        local yIndex = math.ceil(index / 5)
        x = (j - 1) * (width + midX) + offsetX
        -- y = mH - (yIndex - 1) * (width + midX) - offsetX
        y = mH - 135
        icon:setPosition(ccp(x,y))
        parent:addChild(icon)

        local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if value.type == "p" then
            G_showPropDetail2(value.key,icon,nil,nil,self.layerNum + 1,88,0)
        end
    end
end



function acDdpResultDialog:dispose()
   
end




