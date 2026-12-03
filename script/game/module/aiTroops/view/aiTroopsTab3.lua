aiTroopsTab3=commonDialog:new()

function aiTroopsTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function aiTroopsTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function aiTroopsTab3:updateTv()
    self.allTb=aiTroopsVoApi:getAiBag(true)

    self.allItemTb={}
    for k,v in pairs(self.allTb) do
        local rd=FormatItem(v)[1]
        local subKey=string.sub(rd.key,1,1)
        if subKey=="f" then
            rd.quality=aiTroopsCfg.fragment[rd.key].quality+100
        elseif subKey=="p" then
            rd.quality=aiTroopsCfg.item[rd.key].quality
        else
            rd.quality=0
        end
        table.insert(self.allItemTb, rd)
    end
    local function sortFun(a,b)
        return a.quality>b.quality
    end
    table.sort(self.allItemTb, sortFun)
    self.tvH=math.ceil(#self.allTb/5)*120
end

function aiTroopsTab3:initTableView()
    self:updateTv()
    self.tvW=G_SW
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,180), self.layerNum, CCSizeMake(self.tvW, G_SH-180-160), callFun, callFun2, self.tvH, self.tvLen)

    local bottomBkg=G_addScale9Sp(self.bgLayer, ccp(20, 25), "ai_bkg2.png", CCRect(80, 60, 1, 1), CCSizeMake(600, 140), {anchorCcp=ccp(0,0)} )
    local costCfg=aiTroopsCfg.wishNeed[1]
    local costItem=FormatItem(costCfg.r)[1]
    local hasNum=aiTroopsVoApi:getAiNum(costItem.key)
    local sy=G_getH(bottomBkg)*0.5
    -- G_addSp(bottomBkg, ccp(80,sy), "blueBg.png", {scale=0.8, anchorCcp=ccp(0,0.5)})
    -- G_addSp(bottomBkg, ccp(80,sy), costItem.pic, {anchorCcp=ccp(0,0.5), scale=0.8})
    local sx=G_getLS(90, 20)
    local ax=G_getLS(0.5, 0)
    G_addItem(bottomBkg, self.layerNum, ccp(sx,40), 80, costItem, {anchorCcp=ccp(ax,0), touchNum=5, isHideInfoPanelNum=true})
    self.hasLb=G_addLb(bottomBkg, ccp(sx, 10), getlocal("aiTroops_lb27",{FormatNumber(hasNum)}), G_getLS(20,16), {anchorCcp=ccp(ax,0)})
    G_addWrapLb(bottomBkg, ccp(150, 100), getlocal("aiTroops_lb89"), G_getLS(22,18), 300, {anchorCcp=ccp(0,1)})

    local function callFun()
        self:updateUI()
    end
    local function xyFun( ... )
        local sd=aiTroopsXYDialog:new()
        sd:init(self.layerNum+1, callFun)
    end

    G_addBtn(bottomBkg, self.layerNum, ccp(G_getW(bottomBkg)-20,sy), getlocal("aiTroops_lb40"), "ac_common_btn5.png", "ac_common_btn6.png", xyFun, {anchorCcp=ccp(1,0.5)})
end

function aiTroopsTab3:tvHandler(cell,idx,cellH)
    local function callFun()
        self:updateUI()
    end
    local function fjFun(idx)
        local item=self.allItemTb[idx]
        local subKey=string.sub(item.key,1,1)
        if subKey=="f" then
            local sd=aiTroopsFJDialog:new()
            sd:init(self.layerNum, callFun, item)
            return false
        end
        return true
    end

    for k,v in pairs(self.allItemTb) do
        local sx=20+((k-1)%5)*120
        local sy=self.tvH-math.ceil(k/5)*120
        -- G_addSp(cell, ccp(sx, sy), "ai_tab3_itemBkg.png", {anchorCcp=ccp(0,0)})
        G_addItem(cell, self.layerNum, ccp(sx, sy), 100, v, {callFun=fjFun, anchorCcp=ccp(0,0), touchNum=2, isShowNum=true, tag=k, isHideInfoPanelNum=true})
    end
end

function aiTroopsTab3:updateUI()
    if self ~= nil and self.tv ~= nil then
        self:updateTv()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local costCfg=aiTroopsCfg.wishNeed[1]
        local costItem=FormatItem(costCfg.r)[1]
        local hasNum=aiTroopsVoApi:getAiNum(costItem.key)
        self.hasLb:setString(getlocal("aiTroops_lb27",{FormatNumber(hasNum)}))
    end
end

function aiTroopsTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
