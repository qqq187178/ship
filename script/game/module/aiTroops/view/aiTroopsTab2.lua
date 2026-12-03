aiTroopsTab2=commonDialog:new()

function aiTroopsTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function aiTroopsTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function aiTroopsTab2:initTableView()
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    self.tvW=G_SW
    self.tvH=math.max(math.ceil(#vo.troops/3)*230, G_SH-160)
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(5,20), self.layerNum, CCSizeMake(self.tvW, G_SH-180), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsTab2:tvHandler(cell,idx,cellH)
    local allAiTb=AITroopsFleetVoApi:getTroops1()
    for k,v in pairs(allAiTb) do
        local hNum=math.ceil(k/3)
        local lNum=k%3==0 and 3 or k%3
        local px=20+(lNum-1)*200
        local py=self.tvH-hNum*230
        self:getCard(cell, ccp(px, py), v, k)
    end
end

function aiTroopsTab2:getCard(parent, pos, aiVo, ixs)
    local function showInfoFun(tag)
        if self.tv:getIsScrolled()==false then
            local function callFun()
                self:updateUI()
            end
            local sd=aiTroopsInfoDialog:new()
            sd:init(self.layerNum, callFun, aiVo)

            if aiTroopsGuideMgr.isGuiding == true then
                aiTroopsGuideMgr:toNextStep()
            end
        end
    end
    local bkg=G_addSp(parent, pos, "ai_bkg_"..aiVo.aiCfg.quality..".png" , {layerNum=self.layerNum, callFun=showInfoFun, touchNum=2, tag=ixs})

    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(25, bkgH-25), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bkg, ccp(25, bkgH-25), aiVo.qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(bkg, ccp(55, bkgH-25), G_LV()..aiVo.lv, 22, {anchorCcp=ccp(0,0.5)})
    local opacity=aiTroopsVoApi:canTips(aiVo)==true and 255 or 0
    G_addSp(bkg, ccp(G_getW(bkg)-5, bkgH-25), "ai_arrow.png" , {opacity=opacity, anchorCcp=ccp(1,0.5)})

    local fColor=G_ColorAiTb[aiVo.aiCfg.quality]
    G_addWrapLb(bkg, ccp(5, 44), aiVo.name, G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0.5), lbType="center", fColor=fColor})
    G_addWrapLb(bkg, ccp(5, 5), getlocal("alliance_boss_degree", {aiVo:getQD()}), G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0), lbType="center"})

    G_addSp(bkg, G_getC(bkg, 0, 10), aiVo.infoIcon , {scale=0.45, anchorCcp=ccp(0.5,0.5)})
    G_addSp(bkg, ccp(G_getW(bkg)-30, 86),  aiVo.defSkillCfg.icon, {scale=0.7, anchorCcp=ccp(0.5,0.5)})

    local isAtt=AITroopsFleetVoApi:isAtt(aiVo.aid)
    if isAtt==true then
        G_addLb(bkg, ccp(10, bkgH-50), getlocal("aiTroops_lb97"), 22, {anchorCcp=ccp(0,0.5)})
    end
end

function aiTroopsTab2:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
