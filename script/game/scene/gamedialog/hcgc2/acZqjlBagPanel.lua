acZqjlBagPanel = smallDialog:new()
function acZqjlBagPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 580
    nc.thisH = 620

    return nc
end


function acZqjlBagPanel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function acZqjlBagPanel:init(layerNum)
    
    self.layerNum = layerNum

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acZqjlBkg.png", CCRect(270, 140, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_btn_lb3"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, cfg, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
    if acZqjlGuide:isStep16()==true then
        acZqjlGuide:toNextStep()
    end
end

function acZqjlBagPanel:initTableView()
    base:addNeedRefresh(self)
    self.tvW=self.thisW
    local bagNum=acZqjlVoApi:getBagCellNum()+1
    self.tvH=math.ceil(bagNum/5)*110+35
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getCellHFun()
        local bagNum=acZqjlVoApi:getBagCellNum()+1
        self.tvH=math.ceil(bagNum/5)*110+35
        print("sljflsdjfl", bagNum, self.tvH)
        return self.tvH
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,85), self.layerNum, CCSizeMake(self.tvW, self.thisH-55-85), callFun, callFun2, self.tvH, self.tvLen, {getCellHFun=getCellHFun})

    G_addWrapLb(self.bgLayer, ccp(20,40), getlocal("hcgc_bag_desc"), G_getLS(20,18), self.thisW-40, {anchorCcp=ccp(0, 0), lbType="center", fColor=ccc3(0,0,0)})
end

function acZqjlBagPanel:tvHandler(cell,idx,cellH)
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local bagNum=acZqjlVoApi:getBagCellNum()
    local bagTb=acZqjlVoApi:getBag()
    local maxNum=acCfg.storageLimit
    local costNum=acCfg.addStorageCost[bagNum-5+1]

    local function buyBagFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.zqjl~=nil then
                    acZqjlVoApi:refreshData(sData.data.zqjl)

                    local diffGems = playerVoApi:getGems()-costNum
                    playerVoApi:setValue("gems",diffGems)

                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end

            end
        end
        socketHelper:zqjl_addstore(costNum, onRequestEnd)
    end

    local function addFun(a,b,idx)
        local isSuccess,cInfo=acZqjlVoApi:addCellByBag(bagTb[idx])
        if isSuccess==true then
            local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
            G_addOneEff(cInfo.dragSp:getParent(), ccp(cInfo.cx, cInfo.cy), 10, "hcgc_eff_c", {anchorCcp=ccp(0.5,0.5), isblend=false, playTb=playTb, isOne=true, childNum=1})
            acZqjlVoApi:removeBag(bagTb[idx][2], idx)
            self:close()
        end
    end

    local cw=100+10
    for i=1,maxNum/5 do
        for j=1,5 do
            local sx=20+(j-1)*cw
            local sy=self.tvH-i*cw
            local idx=(i-1)*5+j
            if idx<=bagNum then
                local iconBkg=G_addSp(cell, ccp(sx, sy), "acZqjl_cell2.png", {anchorCcp=ccp(0,0)})
                iconBkg:setScale(100/G_getW(iconBkg))
                if bagTb[idx] and bagTb[idx][2]then
                    local itemObj={zqjl={}}
                    itemObj.zqjl[bagTb[idx][2]]=1
                    local item=FormatItem(itemObj)[1]

                    local icon=G_addSp(cell, ccp(sx, sy), item.pic, {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=addFun, tag=idx})
                    icon:setScale(100/G_getW(icon))
                    -- G_addLb(icon, ccp(G_getW(icon)-2, 2), "x"..item.num, 20, {anchorCcp=ccp(1, 0)})
                    -- G_addItem(cell, self.layerNum, ccp(sx,sy), 100, item, {anchorCcp=ccp(0,0), touchNum=3, childNum=3})
                    local function infofun()
                       acZqjlVoApi:showCellInfoPanel(self.layerNum, item.key)
                    end
                    G_addBtn(cell, self.layerNum, ccp(sx+G_getW(iconBkg), sy+G_getH(iconBkg)), "", "new_info_btn.png","new_info_btn_down.png", infofun, {scale=0.9, anchorCcp=ccp(0.5,0.5), touchNum=4})
                end
            elseif idx==bagNum+1 and bagNum<maxNum then
                local function callCloseFun()
                    self:close()
                end
                local function buyFun()
                    local tipStr=getlocal("hcgc_cell_bag_buy_tips", {costNum})
                    G_checkGem(costNum,tipStr,self.layerNum,buyBagFun,callCloseFun,"acZqjlBkg.png")
                end
                self.addbBtn=G_addSp(cell, ccp(sx, sy), "acZqjl_cell2.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=buyFun, opacity=150})
                self.addbBtn:setScale(100/G_getW(self.addbBtn))
                G_addWrapLb(self.addbBtn, ccp(0,G_getH(self.addbBtn)*0.5), getlocal("hcgc_cell_info_unlock"), G_getLS(20,18), G_getW(self.addbBtn), {anchorCcp=ccp(0, 0.5), lbType="center"})

                local btnX=G_getW(self.addbBtn)*0.5
                G_addBtn(self.addbBtn, self.layerNum, ccp(btnX, -20), "", "newUI_btn6.png","newUI_btn6.png", buyFun, {anchorCcp=ccp(0.5,0.5), scale=0.6})
                local gemsp=G_addSp(self.addbBtn, ccp(btnX,-18), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=0.8})
                self.gemsLb=G_addLb(self.addbBtn, ccp(btnX,-18), costNum, 20, {anchorCcp=ccp(0,0.5)})
            end
        end
    end
end

