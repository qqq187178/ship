
-- 恭喜获得面板 有动画 
-- 一个奖励居中，多个奖励分行展示，一行5个，最多10个
rewardGetActionSD=newSmallDialog:new()

function rewardGetActionSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/warLand/warLandGetActionImage")
    return nc
end

function rewardGetActionSD:dispose()
    G_rp("public/warLand/warLandGetActionImage")
end

function rewardGetActionSD:initOtherParams(params)
    if params and params.rewardTb then
        self.rewardTb = params.rewardTb
    end
    if params and params.skipFlag then
        self.skipFlag = params.skipFlag
    end
    if params and params.noFormat then
        self.noFormat = params.noFormat
    end
end

function rewardGetActionSD:initContent()
    
    self.bgLayer:setPositionY(G_SH/2+100)
    self.blackTouchCloseBg:setOpacity(255)
    self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 4)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-105), getlocal("ac_bsky_get_title"), G_getLS(36, 26), 280, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,isBold=true})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, -50), getlocal("achievement_lb9"), 20, 280, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=10,isBold=true,fColor=G_ColorGray2})

    local rowNum = #self.rewardTb
    if rowNum > 5 then
        rowNum = 5
    end

    local posXTb = G_getIconSequencePosx(2,120,self.dialogWidth/2,rowNum)
    local posY = self.dialogHeight - 150
    local rwdNode = G_addNode(self.bgLayer, ccp(9999, 9999), {anchorCcp=ccp(0, 0)})
    local propSpTb = {}
    for k, v in pairs(self.rewardTb) do
        local item
        if self.noFormat == true then
            item = v
        else
            item = FormatItem(v, nil, true)[1]
        end
        local py = rowNum == 1 and (self.dialogHeight - 255) or (posY - 50 - math.floor((k-1)/rowNum) * 130)
        propSpTb[k] = G_addNode(rwdNode, ccp(posXTb[(k-1)%rowNum+1], py), {anchorCcp=ccp(0, 0)})
        G_addItem(propSpTb[k], self.layerNum, ccp(0, 0), 100, item, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=true,showFdj=true,childNum=1})
    end

    rwdNode:setVisible(false)

    local function showRewardHandler()

        if G_isNull(self.actionNode) == false then
            self.actionNode:removeFromParentAndCleanup(true)
            self.actionNode = nil
        end
        
        rwdNode:setPosition(0, 0)
        rwdNode:setVisible(true)

        for k, v in pairs(propSpTb) do
            if G_isNull(v) == false then
                G_addOneEff(v, ccp(0, -10), 6, "warLand_getEff2_", {delay = 0.1, isOne = true, childNum=10, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end

    if self.skipFlag == true then
        showRewardHandler()
    else
        self.actionNode = G_addNode(self.bgLayer, ccp(0, 0))

        local actionSp = G_addOneEff(self.actionNode, ccp(self.dialogWidth/2, self.dialogHeight-265), 14, "warLand_getEff1_", {delay = 0.1, isOne = true, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, delayTime1=0, callBack=showRewardHandler})

        local function skipHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if G_isNull(self.actionNode) == false then
                self.actionNode:removeFromParentAndCleanup(true)
                self.actionNode = nil
                showRewardHandler()
            end
        end
        G_addScale9Sp(self.actionNode, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW*2, G_SH*2), {layerNum=self.layerNum, touchNum=9, callFun=skipHandler,anchorCcp=ccp(0.5, 0.5), opacity=0})

    end
end



