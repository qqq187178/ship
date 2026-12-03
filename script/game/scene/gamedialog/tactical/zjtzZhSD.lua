
-- 组件拓展 多余道具转换
zjtzZhSD=newSmallDialog:new()

function zjtzZhSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/infoStation")
    return nc
end

function zjtzZhSD:dispose()
    G_rp("public/infoStation")
end

function zjtzZhSD:initOtherParams(params)
    self.refreshFun = params.refreshFun
end

function zjtzZhSD:initContent()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.conW*0.5, self.conH), "infoStation_bkg3.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    local sy = self.conH-30
    G_addWrapLb(self.bgLayer, ccp(self.conW*0.5, sy), getlocal("zjtz_zz_desc"), 20, self.conW-30, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    sy = sy - 88
    local iconSp = G_addSp(self.bgLayer, ccp(self.conW*0.5, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5)})
    G_addSp(iconSp, G_getC(iconSp), "zjtz_wh.png", {anchorCcp=ccp(0.5,0.5), childNum = 4})

    local costItem = FormatItem(componentUpCfg.produceprop)[1]
    local hasNum = tacticalVoApi:getPropNumByType(costItem.key)
    local costNum = componentUpCfg.convertnum
    local icon = G_addItem(self.bgLayer, self.layerNum, ccp(0, 100), 40, costItem, {anchorCcp=ccp(0,0.5), touchNum=2, isNoBg=true})
    local numLb = G_addLb(self.bgLayer, ccp(0, 100), hasNum.."/"..costNum, 20, {anchorCcp=ccp(0,0.5), fColor=costNum>hasNum and G_ColorRed})
    local sx = (self.conW - 40 - G_getW(numLb))*0.5
    icon:setPositionX(sx)
    numLb:setPositionX(sx+40)

    local function sureFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                FormatItem2(sData.data.reward, nil, true)
                if self.refreshFun then
                    self.refreshFun()
                end
                self:close()
            end
        end
        local canNum = math.floor(hasNum/costNum)
        socketHelper:component_exchange(canNum, requestCallBack)
    end
    local btn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.conW*0.5, 36), getlocal("zjtz_zz"), "newUI_btn4.png","newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0)})
    btn:setEnabled(costNum<=hasNum)
end

