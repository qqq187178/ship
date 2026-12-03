acSjglTab2=commonDialog:new()

function acSjglTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acSjglTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    self.appear = vo.appear

    self:initTableView()
    return self.bgLayer
end


function acSjglTab2:initTableView()
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    
    local str = "ac_sjgl_banner.png"
    local infoStr = "ac_sjgl_info"
    local banner = G_addSp_noPlist(self.bgLayer, "public/acSjgl/sjglBkg2.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    local lb1,lb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)/2,G_getH(banner)-95), {anchorCcp=ccp(0.5,0.5),type=0,childNum=99})
    lb1:setColor(G_textColor)
    local paramTb ={{},{},{},{acCfg.atime[1],acCfg.atime[2],acCfg.atime[3]},}
    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner)-5,G_getH(banner)-95), 4, infoStr, {anchorCcp=ccp(1,0.5),touchNum=9,childNum=99,paramTb=paramTb})

    self.selTb = {}

    self.tvW = G_getW(banner)
    local len=#acCfg.assign
    local cellH=160
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(banner, ccp(0,370), self.layerNum, CCSizeMake(self.tvW, 610), callFun, callFun2, cellH, len)

    G_addWrapLb(banner, ccp(G_getW(banner)/2,337), getlocal("ac_sjgl_lb3",{acCfg.atime[1],acCfg.atime[2],acCfg.atime[3]}), G_getLS(20,18), self.tvW-40, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = ccc3(227,130,109)})

    self.type2TLb = G_addLb(banner,ccp(G_getW(banner)/2,370+610+20),getlocal("arena_numLeft",{self:getAtime()}),G_getLS(20,18),{anchorCcp=ccp(0.5,0.5)})
end

function acSjglTab2:getAtime()
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    local tempNum2 = math.min(math.floor((vo.type1T or 0) / acCfg.atime[1]),acCfg.atime[3]) * acCfg.atime[2] + acCfg.gconvert - (vo.type2T or 0)
    return tempNum2
end

function acSjglTab2:tvHandler(cell,idx,cellH)
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    if acCfg.assign[idx+1] then
        local cfg = acCfg.assign[idx+1]
        local cellBg = G_addSp(cell, ccp(self.tvW/2,cellH/2), "acSjgl_cellBg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

        local function selCostItem()
            local function callBack(_,itemKey)
                self.selTb[idx+1] = itemKey
                self:updateUI()
            end
            acSjglVoApi:selItemType2(cfg.pool,self.layerNum+1,callBack)
        end
        local fixY = 10
        local costItemBg = G_addSp(cellBg, ccp(80,G_getH(cellBg)/2+fixY), "acSjgl_itemBg.png", {callFun = selCostItem,anchorCcp=ccp(0.5,0.5), childNum=3, layerNum=self.layerNum, touchNum=1})
        G_addSp(costItemBg, ccp(G_getW(costItemBg)-10,G_getH(costItemBg)-10), "acSjgl_rMark.png", {anchorCcp=ccp(0.5,0.5), childNum=6})

        G_addSp(cellBg, ccp(195,G_getH(cellBg)/2+fixY), "acSjgl_arrow.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        local rItemBg = G_addSp(cellBg, ccp(310,G_getH(cellBg)/2+fixY), "acSjgl_itemBg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addLb(cellBg,ccp(195,G_getH(cellBg)/2+33+fixY),cfg.propnum..":1",20,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorGreenNew})


        local rewardItem
        if not self.selTb[idx+1] then
            G_addSp(costItemBg, ccp(G_getW(costItemBg)/2,G_getH(costItemBg)/2), "acSjgl_plus.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addSp(rItemBg, getCenterPoint(rItemBg), "acSjgl_"..cfg.pool..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        else
            local item1 = {p={{}}}
            item1.p[1][self.selTb[idx+1]] = 1
            G_addItem(costItemBg, self.layerNum, ccp(G_getW(costItemBg)/2,G_getH(costItemBg)/2), 100, FormatItem(item1)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=false,touchNum=-110})
            for k, v in pairs(FormatItem(acCfg[cfg.pool])) do
                if propCfg[v.key].useTimeDecrease == propCfg[self.selTb[idx+1]].useTimeDecrease then
                    local item1 = {p={{}}}
                    item1.p[1][v.key] = 1
                    G_addItem(rItemBg, self.layerNum, getCenterPoint(rItemBg), 100, FormatItem(item1)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=false,touchNum=-110})
                    rewardItem = FormatItem(item1)[1]
                end
            end
            local costNumBg = G_addSp(costItemBg, ccp(G_getW(costItemBg)/2,-3), "acSjgl_numBg1.png", {anchorCcp=ccp(0.5,1), childNum=6})
            G_addLb(costNumBg,getCenterPoint(costNumBg),bagVoApi:getItemNumId(tonumber(RemoveFirstChar(self.selTb[idx+1]))),20,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorGreenNew})
        end

        local function getReward()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if not self.selTb[idx+1] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sjgl_lb6"),30)
                do return end
            end

            local itemNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(self.selTb[idx+1])))
    
            local function selectCallBack(selectNum)
                local needNum = cfg.propnum * selectNum
                if itemNum < needNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                    do return end
                end
                local function callBack()
                    self:updateUI()
                end
                acSjglVoApi:aConver(idx+1,selectNum,self.selTb[idx+1],callBack)
            end
        

            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum + 1
            params.titleStr = getlocal("code_gift")
            params.width = 540
            params.height = 450
            params.jpgBg = true
        
            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = selectCallBack
            params.dataTb.item = rewardItem
            params.dataTb.btn = { pic = "newUI_btn1.png", str = getlocal("code_gift")}
            local tempNum1 = math.floor(itemNum/cfg.propnum)
            local vo = acSjglVoApi:getAcVo()
            local acCfg = acSjglVoApi:getCfg()
            local tempNum2 = math.min(math.floor((vo.type1T or 0) / acCfg.atime[1]),acCfg.atime[3]) * acCfg.atime[2] + acCfg.gconvert - (vo.type2T or 0)
            params.dataTb.selectMax = math.min(tempNum1,tempNum2)
            if tempNum2 < 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_jsyx_lab1"),30)
                do return end
            elseif tempNum1 < 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                do return end
            end
            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
            params.dataTb.costItem = { pic = propCfg[self.selTb[idx+1]].icon, num = cfg.propnum, scale = 0.3}
            -- params.dataTb.botStr = getlocal("ac_kjjh_lb_deduct")
            -- params.dataTb.deductCoinNum = acBjkjjhVoApi:getAcItemNum(coinKey)
            G_showSelectNumNewSD(params)
        end
        local gotoBtn = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-100, G_getH(cellBg)/2+fixY), getlocal("code_gift"), "newUI_btn1.png", "newUI_btn1.png", getReward, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    end
end

function acSjglTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        self.type2TLb:setString(getlocal("arena_numLeft",{self:getAtime()}))
    end
end

function acSjglTab2:dispose()

    G_rj("public/acSjgl/sjglBkg2.jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
