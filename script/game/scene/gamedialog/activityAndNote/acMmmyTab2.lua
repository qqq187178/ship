acMmmyTab2=commonDialog:new()

function acMmmyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acMmmyTab2:dispose()
    self.boxTb = nil
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    G_rj("public/acMmmy/acMmmy_bkg2.jpg")

end

function acMmmyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.boxTb = nil
    
    self:initTableView()

    return self.bgLayer
end

function acMmmyTab2:initTableView()
    local sy=G_SH-G_is5x(178,G_SH*2)
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acMmmyVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel1)/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0),childNum=12})
    timeLabel1:setPositionX(G_SW/2 - G_getW(timeLabel11)/2)
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("ac_jtzg_lab4")..":", fontSize, {anchorCcp=ccp(0.5, 1),childNum=12,fColor=G_subTitleColor})
    local timeLabel22 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel2)/2, sy), timeStr2, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    timeLabel2:setPositionX(G_SW/2 - G_getW(timeLabel22)/2)
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 6, "ac_mmmy_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, touchNum=7})

    G_addSp_noPlist(self.bgLayer,"public/acMmmy/acMmmy_bkg2.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acMmmy_boxdbg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    local tipBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_is5x(G_SH-200,-G_SH)), "acMmmy_boxtipbg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
    G_addWrapLb(tipBg, ccp(G_getW(tipBg)/2, G_getH(tipBg)/2), getlocal("acMmmy_lb12"), G_getLS(20,18), G_getW(tipBg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

    local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()

    local posTb = {ccp(165,G_is5x(G_SH-485,G_SH-360)),ccp(G_SW-165,G_is5x(G_SH-485,G_SH-360)),ccp(165,G_is5x(G_SH-885,G_SH-760)),ccp(G_SW-165,G_is5x(G_SH-885,G_SH-760))}
    self.boxTb = {}
    for k, v in pairs(cfg.boxList) do
        local boxCfg = v
        local boxIdx = tonumber(RemoveFirstChar(k))
        local boxBg = G_addSp(self.bgLayer, posTb[boxIdx], "acMmmy_boxbg"..boxIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addSp(boxBg, ccp(G_getW(boxBg)/2,G_getH(boxBg)/2+30), "acMmmy_box_b"..boxIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addWrapLb(boxBg, ccp(G_getW(boxBg)/2,G_getH(boxBg)-26), getlocal("acMmmy_name_"..k), G_getLS(20,18), 190, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

        local rewardTb = FormatItem(boxCfg.r)
        local itemW,itemS = 55,10
        local itemPosX,itemPosY = G_getW(boxBg)/2-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,113.5
        for k, v in pairs(rewardTb) do
            G_addItem(boxBg, self.layerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
            itemPosX = itemPosX + itemW + itemS
        end

        self.boxTb[boxIdx] = {}
        self.boxTb[boxIdx].boxId = k

        self.boxTb[boxIdx].numPic = G_addSp(boxBg, ccp(G_getW(boxBg)-20,G_getH(boxBg)-20), "acMmmy_boxnumbg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        self.boxTb[boxIdx].numLb = G_addLb(self.boxTb[boxIdx].numPic, ccp(G_getW(self.boxTb[boxIdx].numPic)/2,29), "000", 20, {anchorCcp=ccp(0.5,0.5)})

        local function openBox()
            local function closeCF()
                if self.parent and self.parent.update then
                    self.parent:update()
                end
            end
            acMmmyVoApi:showUseSD(k,self.layerNum+1,closeCF)
        end
        self.boxTb[boxIdx].btn1 = G_addBtn(boxBg,self.layerNum,ccp((v.canUp == 0) and G_getW(boxBg)/2 or 75,40),getlocal("activity_openyear_fd_open",{}),"acMmmy_boxbtn1.png","acMmmy_boxbtn1.png",openBox,{fColor=G_ColorBlack,anchorCcp=ccp(0.5,0.5),touchNum=3})

        local function upgradeBox()
            local function closeCF()
                if self.parent and self.parent.update then
                    self.parent:update()
                end
            end
            if v.canUp == 1 then
                acMmmyVoApi:showUpgradeSD(k,self.layerNum+1,closeCF)
            end
        end
        self.boxTb[boxIdx].btn2 = G_addBtn(boxBg,self.layerNum,ccp(215,40),getlocal("upgradeBuild",{}),"acMmmy_boxbtn2.png","acMmmy_boxbtn2.png",upgradeBox,{fColor=G_ColorBlack,anchorCcp=ccp(0.5,0.5),touchNum=3})

        if v.canUp == 0 then
            self.boxTb[boxIdx].btn2:setPositionX(G_SW)
        end
    end


    self:updateUI()
end



function acMmmyTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self.boxTb and next(self.boxTb) then
            local vo = acMmmyVoApi:getAcVo()
            local cfg = acMmmyVoApi:getAcCfg()
            for k, v in pairs(self.boxTb) do
                local boxNum = vo[self.boxTb[k].boxId] or 0
                self.boxTb[k].numLb:setString(boxNum)

                if boxNum < 1 then
                    self.boxTb[k].btn1:setEnabled(false)
                else
                    self.boxTb[k].btn1:setEnabled(true)
                end

                if not cfg.boxList[self.boxTb[k].boxId].upCost then
                    self.boxTb[k].btn2:setEnabled(false)
                else
                    if boxNum < cfg.boxList[self.boxTb[k].boxId].upCost then
                        self.boxTb[k].btn2:setEnabled(false)
                    else
                        self.boxTb[k].btn2:setEnabled(true)
                    end
                end
                
            end
        end
    end
end