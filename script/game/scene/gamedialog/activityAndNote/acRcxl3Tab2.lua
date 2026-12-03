acRcxl3Tab2=commonDialog:new()

function acRcxl3Tab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acRcxl3Tab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acRcxl3Tab2:initTableView()
    local acCfg = acRcxl3VoApi:getCfg()
    local vo=acRcxl3VoApi:getAcVo()

    self:sortShopList()

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 170), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_rcxl3_infoS",{touchNum=5, scale=1})

    local function nilFun()
        return
    end
    G_addItem(self.bgLayer, self.layerNum, ccp(G_SW/2-5,G_SH-395), 30, FormatItem(acCfg.acProp)[1], {anchorCcp=ccp(1,0.5),isShowNum=false,isNoBg=true,callFun=nilFun})
    self.coinNumLb = G_addLb(self.bgLayer, ccp(G_SW/2+5,G_SH-395), vo.currency, 20, {anchorCcp=ccp(0,0.5),fColor=G_tabTitleColorSelected})

    local tvY = 5
    local len=#acCfg.shopList
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), self.layerNum, CCSizeMake(G_SW, G_SH-420), callFun, callFun2, cellH, len)
end

function acRcxl3Tab2:sortShopList()
    local acCfg = acRcxl3VoApi:getCfg()
    local vo = acRcxl3VoApi:getAcVo()
    self.shopList = {}

    self.shopList = acCfg.shopList
end

function acRcxl3Tab2:tvHandler(cell,idx,cellH)
    local acCfg = acRcxl3VoApi:getCfg()
    local vo=acRcxl3VoApi:getAcVo()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acRcxl3_cell.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,140))
    backSprie:setPosition(ccp((G_VisibleSizeWidth)/2,cellH))
    cell:addChild(backSprie,1)

    local iconW = 100
    local coinItem = FormatItem(acCfg.acProp)[1]
    coinItem.num = self.shopList[idx+1].cost
    local coinIcon = G_addItem(backSprie, self.layerNum, ccp(30,G_getH(backSprie)/2), iconW, coinItem, {anchorCcp=ccp(0,0.5),isHideHasNum=true,isShowNum=true})
    local arrowPic = G_addSp(backSprie, ccp(30+iconW+20,G_getH(backSprie)/2), "acRcxl3_arrow1.png", {anchorCcp=ccp(0,0.5)})
    local buyItem = G_addItem(backSprie, self.layerNum, ccp(30+iconW+20+G_getW(arrowPic)+20,G_getH(backSprie)/2), iconW, FormatItem(self.shopList[idx+1].r)[1], {anchorCcp=ccp(0,0.5),isShowNum=true})

    if FormatItem(self.shopList[idx+1].r)[1].type=="p" then
        G_showPropDetail2(FormatItem(self.shopList[idx+1].r)[1].key,buyItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
    end

    local function getReward()
        if vo.currency < self.shopList[idx+1].cost then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            return
        end
        local function callback(num)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.rcxl3 then
                    acRcxl3VoApi:updateData(sData.data.rcxl3) 
    
                    if sData.data.rcxl3.reward then
                        FormatItem2(sData.data.rcxl3.reward, true, true)
                    end
                    self.parent:update()
                    G_dadian2("ac_rcxl3_shop_"..(idx+1),num)
                end
            end
            socketHelper:rcxl3_shop(idx+1,num,realSwitchSubTab)
        end
        local maxNum = math.min(math.floor(vo.currency/self.shopList[idx+1].cost),self.shopList[idx+1].limit-vo.shopList[idx+1])
        local sd=acRcxl3ExchangeSDialog:new()
        sd:init(self.layerNum+1,self.shopList[idx+1].r,acCfg.acProp,{self.shopList[idx+1].cost},{callback=callback,maxNum=maxNum,needFormat=true})
    end

    local btnStr = getlocal("code_gift")
    local btnPic = "newUI_btn3.png"
    local btnCallFun = getReward
    local btnEnable = true
    if vo.shopList[idx+1]>=self.shopList[idx+1].limit or vo.currency < self.shopList[idx+1].cost then
        btnEnable = false
    end
    local numS = self.shopList[idx+1].limit - vo.shopList[idx+1]
    if numS < 0 then
        numS = 0
    end

    local buyBtn = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-20,G_getH(backSprie)/2), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
    local tempLb = G_addLb(buyBtn, ccp(G_getW(buyBtn)/2,70), getlocal("ac_redbagback_lb3",{numS,self.shopList[idx+1].limit}), 25, {anchorCcp=ccp(0.5,0.5)})
    if numS == 0 then
        tempLb:setColor(G_notOwnedColor)
    end

end

function acRcxl3Tab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acRcxl3VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acRcxl3Tab2:checkCanRefresh() == true then
                --在此刷新
                self.coinNumLb:setString(vo.currency)
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acRcxl3Tab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
