heroMinisterTab3 ={}
function heroMinisterTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function heroMinisterTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.curTabIdx=1
    self.tabTb={}
    self:initTableView()
    return self.bgLayer
end

function heroMinisterTab3:initTableView()
    local function clkTabFun(a,b,tag)
        print("clkTabFun", self.curTabIdx, tag)
        if tag==self.curTabIdx then
            do return end
        end
        self.tabTb[self.curTabIdx][1]:setOpacity(0)
        self.tabTb[self.curTabIdx][2]:setOpacity(255)
        self.curTabIdx=tag
        self.tabTb[self.curTabIdx][1]:setOpacity(255)
        self.tabTb[self.curTabIdx][2]:setOpacity(0)
        self:updateUI()
    end

    local sy=G_SH-158
    local btnW=124
    for i=1,3 do
        local opacity1=self.curTabIdx==i and 255 or 0
        local opacity2=self.curTabIdx==i and 0 or 255
        local btnX=110+(i-1)*(btnW+10)
        local btn1=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_btn"..(i*2+2)..".png", {layerNum=self.layerNum, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity1, tag=i})
        local btn2=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_btn"..(i*2+1)..".png", {layerNum=self.layerNum, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity2, tag=i})

        local btnLb=G_addWrapLb(self.bgLayer, ccp(btnX+2, sy), getlocal("heroMiniSter_tab3_"..i), G_getLS(20,18), btnW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
        table.insert(self.tabTb, {btn1, btn2})
    end

    self.tvW=G_SW
    self.tvH=sy-35
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function heroMinisterTab3:tvHandler(cell,idx,cellH)
    local rdTb=heroMinisterVoApi:getBag(self.curTabIdx)
    self:showTab(cell,idx,cellH, rdTb)
end

function heroMinisterTab3:showTab(cell,idx,cellH, dataTb)
    local function callBack()
        self:updateUI()
    end
    local function fjFun(tag)
        local item=dataTb[tag]
        heroMinisterVoApi:showFJDialog(self.layerNum+1, item.key, callBack)
    end

    local function hcFun(tag)
        local item=dataTb[tag]
        local isHave,needNum,hcId,nameStr=self:isHave(item.key)
        local hasNum=heroMinisterVoApi:getBagNum(item.key)

        local function goFun()
            local function getDataback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    heroMinisterVoApi:updateData(sData)
                    self:updateUI()

                    local tipStr=getlocal("heroMiniSter_lb49", {nameStr})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,nil)
                end
            end
            if self.curTabIdx==1 then
                socketHelper:minister_upgrade(hcId, getDataback)
            else
                socketHelper:minister_skill(hcId, getDataback)
            end
        end

        if hasNum<needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb81"),28,nil,nil)
        else
            local tipStr=getlocal("heroMiniSter_lb48", {needNum, nameStr})
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFun,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end

    local bgTb={"greenBg.png", "blueBg.png", "redBg.png"}
    for k,v in pairs(dataTb) do
        local x=(k-1)%5
        local y=math.ceil(k/5)-1
        local itemW=100
        local pos=ccp(30+x*(itemW+20), self.tvH-y*(itemW+20)-10)

        if self.curTabIdx==3 then
            G_addItem(cell, self.layerNum, pos, itemW, v, {anchorCcp=ccp(0,1), touchNum=5, tag=k, isShowNum=true, isHideInfoPanelNum=true})
        else
            if self.curTabIdx==1 then
                local quality=ministerCfg.mFragmentList[v.key].quality
                G_addSp(cell, pos, bgTb[quality], {anchorCcp=ccp(0,1)})
            else
                G_addSp(cell, pos, "minister_itemBkg.png", {anchorCcp=ccp(0,1)})
            end
            local isHave=self:isHave(v.key)
            if isHave==true then
                G_addItem(cell, self.layerNum, pos, itemW, v, {anchorCcp=ccp(0,1), touchNum=5, callFun=fjFun, tag=k, isShowTip=false, isShowNum=true})
            else
                G_addItem(cell, self.layerNum, pos, itemW, v, {anchorCcp=ccp(0,1), touchNum=5, callFun=hcFun, tag=k, isShowTip=false, isShowNum=true})
            end
        end
    end
end

function heroMinisterTab3:isHave(id)
    local isHave = false
    local cfg
    local hcId=0
    local needNums=0
    local nameStr=""
    if self.curTabIdx==1 then
        cfg=ministerCfg.mFragmentList[id]
        hcId=cfg.mid
        needNums=cfg.needNums
        local allMid=heroMinisterVoApi:getMinisterTb()
        isHave=allMid[hcId]~=nil
        nameStr=ministerCfg.ministerList[hcId].name
    elseif self.curTabIdx==2 then
        cfg=ministerCfg.sFragmentList[id]
        hcId=cfg.eid
        needNums=cfg.needNums
        local allEid=heroMinisterVoApi:getSkillTb()
        isHave=allEid[hcId]~=nil
        nameStr=ministerCfg.buffEffectList[hcId].name
    end

    return isHave,needNums,hcId,getlocal(nameStr)
end

function heroMinisterTab3:updateUI()
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
